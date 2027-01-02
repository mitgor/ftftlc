// MIT License, see LICENSE
#pragma once
#include "arch/differences.h"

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

    bool can_pair(const Module& m, Function& f) const {
        return gap <= INT32_MAX - 192 && WordLoops::private_zmm_bank(m, f);
    }

    void emit(const Module& m, Function& f) {
        Block *wide = f.new_block(), *tail = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), rest(f, tail);
        Inst* end = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -4)});
        Inst* safe = init.cmp(Op::Ne, end, init.constant(Ty::I32, 0));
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
        if (capacity) {
            // A proven unsigned upper bound also covers end = bound & ~3.
            bool bounded = entry_decides(c.pre, true, [&](const Inst* g, bool taken) {
                if (g->op != (taken ? Op::Ule : Op::Ugt) || g->ops[0] != c.bound || !g->ops[1]->is_const())
                    return -1;
                return u32(g->ops[1]->imm) <= capacity ? 1 : -1;
            });
            if (!bounded) require(init.cmp(Op::Ule, end, init.constant(Ty::I32, capacity)));
        } else {
            Inst* n = init.make(Op::ZExt, Ty::I64, {end});
            Inst* size = init.make(Op::Mul, Ty::I64, {n, init.constant(Ty::I64, stride)});
            require(init.cmp(Op::Ule, size, init.constant(Ty::I64, i64{1} << 32)));
            for (Inst* p : {src, init.offset(src, gap)})
                require(separate(init, p, size, dst, output));
        }
        Inst* limit = plus(init, dst, output);
        // A 32-byte signed dot fits in two YMM loads. Split x into
        // (x & 127) - (x & 128) to avoid four widening loads.
        const bool split = !sad && stride == 32;
        auto splat = [&](i32 word) -> Inst* {
            if (!split) return nullptr;
            Inst* v = init.make(Op::Splat, Ty::V256, {init.constant(Ty::I32, word)});
            v->mem = Ty::I32;
            return v;
        };
        Inst *low = splat(0x7f7f7f7f), *high = splat(i32(0x80808080)), *ones = splat(0x10001);
        Block* fast = nullptr;
        Inst* minus = nullptr;
        if (sad && stride >= 64 && gap <= INT32_MAX - (4 * stride - 64) &&
            WordLoops::private_zmm_bank(m, f)) {
            // Share the existing range and alias checks. Feature bit 0
            // requires AVX-512F/BW/VL and OS support for the high ZMM bank.
            Block *quad = f.new_block(), *dispatch = f.new_block();
            init.end(safe, dispatch, c.body);
            dispatch->preds = {c.pre};
            IRBuilder choose(f, dispatch);
            Inst* addr = choose.make(Op::GlobalAddr, Ty::I64);
            set_imm(addr, m.avx_vnni_flag);
            Inst* flag = choose.load(Ty::I32, Ty::I32, addr);
            Inst* enabled = choose.make(Op::And, Ty::I32, {flag, choose.constant(Ty::I32, 1)});
            Inst* base = choose.offset(src, x86_sad_bias(gap, stride / 64));
            choose.branch(choose.cmp(Op::Ne, enabled, choose.constant(Ty::I32, 0)), quad, wide);
            IRBuilder loop(f, quad);
            Inst* a = loop.make(Op::Phi, Ty::I64, {base});
            Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
            Inst* sums = loop.make(Op::VMem, Ty::None, {a, out});
            sums->imm = x86_vmem_sad4 | (i64(stride / 64) << 32) | u32(gap);
            add_operand(a, loop.offset(a, 4 * stride));
            Inst* next = loop.offset(out, 16);
            add_operand(out, next);
            loop.branch(loop.cmp(Op::Ne, next, limit), quad, tail);
        } else if (split && m.avx_vnni_flag >= 0) {
            Block* dispatch = f.new_block();
            fast = f.new_block();
            minus = splat(-1);
            init.end(safe, dispatch, c.body);
            dispatch->preds = {c.pre};
            IRBuilder choose(f, dispatch);
            Inst* addr = choose.make(Op::GlobalAddr, Ty::I64);
            set_imm(addr, m.avx_vnni_flag);
            Inst* flag = choose.load(Ty::I32, Ty::I32, addr);
            bool paired = can_pair(m, f);
            Block* check = paired ? f.new_block() : fast;
            choose.branch(choose.cmp(Op::Ne, flag, choose.constant(Ty::I32, 0)), check, wide);
            if (paired) {
                // end is a nonzero multiple of four. Leave an odd number of
                // quartets to the VEX loop so no new scalar cleanup is needed.
                Block *setup = f.new_block(), *eight = f.new_block();
                IRBuilder test(f, check), start(f, setup), loop(f, eight);
                Inst* enabled = test.make(Op::And, Ty::I32, {flag, test.constant(Ty::I32, 1)});
                Inst* odd = test.make(Op::And, Ty::I32, {end, test.constant(Ty::I32, 4)});
                test.branch(test.cmp(Op::Ugt, enabled, odd), setup, fast);
                Inst* a = loop.make(Op::Phi, Ty::I64, {src});
                Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
                // Place partial sums for dots 0..7 in the same order in
                // both halves, so one extract and add finish all eight.
                constexpr u32 order[] = {0, 8, 1, 9, 2, 10, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15};
                Inst* index = start.make(Op::GlobalAddr, Ty::I64);
                set_imm(index, pool_constant(m, f, reinterpret_cast<const u8*>(order), sizeof(order)));
                start.make(Op::VMem, Ty::None, {index, high})->imm = x86_vmem_dot_setup;
                start.branch(nullptr, eight);
                Inst* dots = loop.make(Op::VMem, Ty::None, {a, out});
                dots->imm = x86_vmem_dot8 | u32(gap);
                add_operand(a, loop.offset(a, 8 * stride));
                Inst* next = loop.offset(out, 32);
                add_operand(out, next);
                loop.branch(loop.cmp(Op::Ne, next, limit), eight, tail);
            }
        } else {
            init.end(safe, wide, c.body);
            wide->preds = {c.pre};
        }
        auto generate = [&](Block* wide, bool vnni) {
            IRBuilder loop(f, wide);
            Inst* a = loop.make(Op::Phi, Ty::I64, {src});
            Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
            auto load = [&](i64 off) {
                Ty t = sad || split ? Ty::V256 : Ty::V128;
                Inst* l = loop.load(t, t, loop.offset(a, off));
                l->set_align(1);
                if (sad || split) return l;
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
            Inst* acc[2];
            Inst* halves[2];
            for (int j = 0; j < 4; ++j) {
                Inst* r = nullptr;
                for (int k = 0; k < stride; k += sad || split ? 32 : 16) {
                    int at = j * stride + k;
                    Inst *x = load(at), *y = load(gap + at);
                    if (vnni) {
                        // XOR converts signed x to unsigned x+128. Form
                        // -128 * sum(y) exactly, then add dot(x+128, y).
                        // Two signed bytes times 128 fit [-32768, 32512].
                        Inst* biased = bin(Op::Xor, 0, Ty::I32, x, high);
                        Inst* part = bin(Op::VOp, ymm | (1 << vop_map_shift) | 4, Ty::I16, high, y);
                        Inst* corr = bin(Op::VOp, ymm | 0xf5, Ty::I32, part, minus);
                        constexpr i64 dot = ymm | vop_dst_src | (1 << vop_map_shift) | 0x50;
                        r = ymm_op(loop, dot, {corr, biased, y}, Ty::I32);
                        break;
                    }
                    if (split) {
                        // VPMADDUBSW is exact here: each pair lies in
                        // [-32768, 32512]. Widen before subtracting because
                        // two (-128)*(-128) terms already sum to 32768.
                        auto sum = [&](Inst* mask) {
                            Inst* part = bin(Op::And, 0, Ty::I32, x, mask);
                            Inst* prod = bin(Op::VOp, ymm | (1 << vop_map_shift) | 4, Ty::I16, part, y);
                            return bin(Op::VOp, ymm | 0xf5, Ty::I32, prod, ones);
                        };
                        Inst* lo = sum(low);
                        Inst* hi = sum(high);
                        r = bin(Op::Sub, 0, Ty::I32, lo, hi);
                        break;
                    }
                    Inst* term = sad ? bin(Op::VSad, 0, Ty::I8, x, y) : bin(Op::VOp, ymm | 0xf5, Ty::I32, x, y);
                    r = r ? bin(Op::Add, 0, sad ? Ty::I64 : Ty::I32, r, term) : term;
                }
                // Reduce each adjacent pair promptly to free a YMM register.
                acc[j & 1] = r;
                if (j & 1) halves[j / 2] = pairs(acc[0], acc[1]);
            }
            // Each SAD qword sums at most 64 byte differences. Its upper
            // dword is zero so the same horizontal adds work for both forms.
            Inst* z = pairs(halves[0], halves[1]);
            Inst* hi = vec(loop, x86_vop_high128, {z}, Ty::I32);
            Inst* lo = vec(loop, x86_vop_low128, {z}, Ty::I32);
            Inst* result = loop.make(Op::Add, Ty::V128, {lo, hi});
            result->mem = Ty::I32;
            loop.store(Ty::V128, out, result)->set_align(1);
            add_operand(a, loop.offset(a, 4 * stride));
            Inst* next = loop.offset(out, 16);
            add_operand(out, next);
            loop.branch(loop.cmp(Op::Ne, next, limit), wide, tail);
        };
        if (fast) generate(fast, true);
        generate(wide, false);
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
        if (w.match(b)) {
            Differences diffs;
            if (diffs.match(f, w))
                diffs.emit(f, w, &m);
            else
                w.emit(f);
        } else if (d.match(f, b))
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
