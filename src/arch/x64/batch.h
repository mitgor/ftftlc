// MIT License, see LICENSE
#pragma once
#include "arch/byte_window.h"

namespace Ftl::Backend::ByteWindows {
// Fuse the horizontal sums of four consecutive reductions. A pair of
// VPHADDD levels leaves four partial results in each 128-bit half.
struct Batch {
    CountedLoop c{};
    Inst *src, *dst;
    i64 gap;
    int stride;
    bool sad;
    static constexpr i64 ymm = vop_l256 | vop_d256 | vop_x256 | vop_y256;
    static bool op(Inst* i, i64 enc) { return i->op == Op::VOp && i->imm == enc; }
    bool match(Function& f, Block* b) {
        if (!counted_loop(b, c) || c.pre->terminator()->op != Op::Br || c.cmp->op != Op::Ult || c.step != 1 ||
            !c.start->is_const(0) || c.iv->ty != Ty::I32 || c.bound->ty != Ty::I32 || b->count_leading(Op::Phi) != 1 ||
            c.exit->count_leading(Op::Phi))
            return false;
        Inst* store = nullptr;
        int loads = 0;
        for (Inst* i : b->insts) {
            if (i->op == Op::Store) {
                if (store || i->mem != Ty::I32 || index_of(i->ops[0]) != c.iv) return false;
                store = i;
            } else if (i->op == Op::Load) {
                if (store || ++loads > 16) return false;
            } else if (i != c.iv && i != b->terminator() && i->op != Op::VSad && !is_pure(i->op))
                return false;
        }
        if (!store || loads < 4 || !std::has_single_bit(u32(loads))) return false;
        dst = store->ops[0]->ops[0];
        Inst* v = store->ops[1];
        sad = v->op == Op::Trunc;
        if (sad) v = v->ops[0];
        if (dst->block == b || v->op != Op::VToInt || v->imm != i64(sad ? VToIntKind::Low64 : VToIntKind::Low32))
            return false;
        auto sum = [&](Inst* a) {
            return a->ty == Ty::V128 && (sad ? op(a, 0xd4) : a->op == Op::Add && a->mem == Ty::I32);
        };
        Inst* s = v->ops[0];
        for (i64 mask : {0xb1, 0x4e}) {
            if (sad && mask == 0xb1) continue;
            if (!sum(s) || !op(s->ops[1], 0x70 | vop_unary | vop_has_imm | (mask << vop_imm_shift)) ||
                s->ops[1]->ops[0] != s->ops[0])
                return false;
            s = s->ops[0];
        }
        if (!sum(s) || !op(s->ops[0], x86_vop_low128) || !op(s->ops[1], x86_vop_high128) ||
            s->ops[0]->ops[0] != s->ops[1]->ops[0])
            return false;
        Inst* acc = s->ops[0]->ops[0];
        int width = sad ? 32 : 16;
        stride = loads * width / 2;
        Inst* base = nullptr;
        for (int off = stride - width; off >= 0; off -= width) {
            if (off && (acc->op != Op::Add || acc->ty != Ty::V256 || acc->mem != (sad ? Ty::I64 : Ty::I32)))
                return false;
            Inst* term = off ? acc->ops[1] : acc;
            if (term->ty != Ty::V256 || (sad ? term->op != Op::VSad : !op(term, ymm | 0xf5))) return false;
            Inst *a = term->ops[0], *d = term->ops[1];
            if (!sad) {
                if (!op(a, x86_vop_pmovx_ymm(true, 0)) || !op(d, x86_vop_pmovx_ymm(true, 0))) return false;
                a = a->ops[0];
                d = d->ops[0];
            }
            for (Inst* t : {a, d})
                if (t->op != Op::Load || t->block != b || t->mem != (sad ? Ty::V256 : Ty::V128)) return false;
            auto [x, xo] = base_offset(a->ops[0]);
            auto [y, yo] = base_offset(d->ops[0]);
            if (x != y || xo != off || yo < 0 || yo > INT32_MAX) return false;
            if (!base) base = x, gap = yo - off;
            if (x != base || yo != gap + off) return false;
            if (off) acc = acc->ops[0];
        }
        if (base->op != Op::Add || base->ops[1]->op != Op::ZExt) return false;
        Inst* scale = base->ops[1]->ops[0];
        if (!rhs(scale, Op::Shl, std::countr_zero(u32(stride))) || scale->ops[0] != c.iv || scale->ty != Ty::I32)
            return false;
        src = base->ops[0];
        if (src->block == b) return false;
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* x : i->ops)
                    if (x->block == b) return false;
        return true;
    }

    void emit(const Module& m, Function& f) {
        Block *wide = f.new_block(), *tail = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide), rest(f, tail);
        Inst* end = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -4)});
        Inst* safe = init.cmp(Op::Uge, c.bound, init.constant(Ty::I32, 4));
        auto require = [&](Inst* t) { safe = init.make(Op::And, Ty::I32, {safe, t}); };
        Inst* output = bytes(init, end);
        // Distinct static arrays need only a capacity check. Also bound the
        // byte offset to preserve the original 32-bit shift before widening.
        i64 capacity = 0;
        if (src->op == Op::GlobalAddr && dst->op == Op::GlobalAddr && src->imm != dst->imm &&
            usize(src->imm) < m.globals.size() && usize(dst->imm) < m.globals.size()) {
            const Global &in = m.globals[src->imm], &out = m.globals[dst->imm];
            if (!in.tls && !out.tls && gap >= 0 && gap < in.size)
                capacity = min(min((i64(in.size) - gap) / stride, i64(out.size) / 4), (i64{1} << 32) / stride);
        }
        if (capacity)
            require(init.cmp(Op::Ule, end, init.constant(Ty::I32, capacity)));
        else {
            Inst* n = init.make(Op::ZExt, Ty::I64, {end});
            Inst* size = init.make(Op::Mul, Ty::I64, {n, init.constant(Ty::I64, stride)});
            require(init.cmp(Op::Ule, size, init.constant(Ty::I64, i64{1} << 32)));
            for (Inst* p : {src, init.offset(src, gap)})
                require(separate(init, p, size, dst, output));
        }
        Inst* limit = plus(init, dst, output);
        init.end(safe, wide, c.body);
        wide->preds = {c.pre, wide};
        Inst* a = loop.make(Op::Phi, Ty::I64, {src});
        Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
        auto load = [&](i64 off) {
            Ty t = sad ? Ty::V256 : Ty::V128;
            Inst* l = loop.load(t, t, loop.offset(a, off));
            l->set_align(1);
            if (sad) return l;
            Inst* w = loop.make(Op::VOp, Ty::V256, {l});
            w->imm = x86_vop_pmovx_ymm(true, 0);
            w->mem = Ty::I16;
            return w;
        };
        auto bin = [&](Op kind, i64 enc, Ty lane, Inst* x, Inst* y) {
            Inst* v = loop.make(kind, Ty::V256, {x, y});
            v->imm = enc;
            v->mem = lane;
            return v;
        };
        auto pairs = [&](Inst* x, Inst* y) { return bin(Op::VOp, ymm | (1 << vop_map_shift) | 2, Ty::I32, x, y); };
        Inst* acc[4];
        for (int j = 0; j < 4; ++j) {
            Inst* r = nullptr;
            for (int k = 0; k < stride; k += sad ? 32 : 16) {
                int at = j * stride + k;
                Inst *x = load(at), *y = load(gap + at);
                Inst* term = sad ? bin(Op::VSad, 0, Ty::I8, x, y) : bin(Op::VOp, ymm | 0xf5, Ty::I32, x, y);
                r = r ? bin(Op::Add, 0, sad ? Ty::I64 : Ty::I32, r, term) : term;
            }
            acc[j] = r;
        }
        // Each SAD qword sums at most 64 byte differences. Its upper
        // dword is zero so the same horizontal adds work for both forms.
        Inst *l = pairs(acc[0], acc[1]), *r = pairs(acc[2], acc[3]);
        Inst* z = pairs(l, r);
        Inst* hi = vec(loop, x86_vop_high128, {z}, Ty::I32);
        Inst* lo = vec(loop, x86_vop_low128, {z}, Ty::I32);
        Inst* result = loop.make(Op::Add, Ty::V128, {lo, hi});
        result->mem = Ty::I32;
        loop.store(Ty::V128, out, result)->set_align(1);
        add_operand(a, loop.offset(a, 4 * stride));
        Inst* next = loop.offset(out, 16);
        add_operand(out, next);
        loop.end(loop.cmp(Op::Ne, next, limit), wide, tail);
        tail->preds = {wide};
        rest.branch(rest.cmp(Op::Ult, end, c.bound), c.body, c.exit);
        add_operand(c.iv, end);
    }
};
inline void lower_avx2(const Module& m, Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Window w{};
        Batch d{};
        if (b->in_handler) continue;
        if (w.match(b))
            w.emit(f);
        else if (d.match(f, b))
            d.emit(m, f);
        else
            continue;
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "AVX2 byte windows");
        }
    }
}
} // namespace Ftl::Backend::ByteWindows
