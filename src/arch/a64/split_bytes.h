// MIT License, see LICENSE
#pragma once
#include "arch/rgba.h"
#include "ir/passes.h"

namespace Ftl::Backend::SplitBytes {
using namespace IR;
using WordLoops::rhs;

// Split interleaved unsigned bytes into two scaled halfword planes.
// Only the low 16 bits are stored, so (x << a) + b followed by << c
// is equivalent to (x << (a+c)) + (b << c) modulo 65536.
struct Plan {
    CountedLoop c{};
    Inst *src = nullptr, *dst[2] = {};
    int shift = 0;
    u32 bias = 0;

    Inst* base(Inst* p) const {
        if (p->op != Op::Add || p->ty != Ty::I64 || p->ops[0]->block == c.body ||
            p->ops[1]->ty != Ty::I64 || !rhs(p->ops[1], Op::Shl, 1) || p->ops[1]->ops[0] != c.iv) return nullptr;
        return p->ops[0];
    }

    bool plane(Inst* store, int k) {
        if (store->mem != Ty::I16 || !(dst[k] = base(store->ops[0]))) return false;
        Inst* x = store->ops[1];
        if (x->op == Op::SExt16 || x->op == Op::ZExt16) x = x->ops[0];
        auto take_shift = [&]() -> u32 {
            if (x->op != Op::Shl || x->ty != Ty::I32 || !x->ops[1]->is_const()) return 0;
            i64 n = x->ops[1]->imm;
            x = x->ops[0];
            return n > 0 && n < 16 ? u32(n) : 16;
        };
        u32 post = take_shift();
        u32 add = 0;
        if (x->op == Op::Add && x->ty == Ty::I32 && x->ops[1]->is_const()) {
            add = (u32(x->ops[1]->imm) << post) & 65535;
            x = x->ops[0];
        }
        int scale = int(post + take_shift());
        if (scale >= 16 || x->op != Op::Load || x->ty != Ty::I32 || x->mem != Ty::I8 ||
            x->mem_signed || x->block != c.body) return false;
        Inst* p = x->ops[0];
        if (k) return rhs(p, Op::Add, 1) && base(p->ops[0]) == src && scale == shift && bias == add;
        shift = scale;
        bias = add;
        src = base(p);
        return src != nullptr;
    }

    bool match(Function& f, Block* b) {
        if (!counted_loop(b, c) || c.cmp->op != Op::Ult || c.step != 1 || !c.start->is_const(0) ||
            c.iv->ty != Ty::I64 || c.bound->ty != Ty::I64 || b->count_leading(Op::Phi) != 1 ||
            b->in_handler || c.exit->count_leading(Op::Phi) || c.pre->terminator()->op != Op::Br) return false;
        int loads = 0, stores = 0;
        for (Inst* i : b->insts) {
            if (i->op == Op::Store) {
                if (stores == 2 || !plane(i, stores++)) return false;
            } else if (i->op == Op::Load) ++loads;
            else if (i != c.iv && i != b->terminator() && !is_pure(i->op)) return false;
        }
        if (loads != 2 || stores != 2) return false;
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b) return false;
        return true;
    }

    void emit(Function& f) {
        using WordLoops::plus;
        using WordLoops::separate;
        Block *setup = f.new_block(), *wide = f.new_block(), *tail = f.new_block();
        wide->vector_loop = true;
        c.pre->take_last();
        IRBuilder ib(f, c.pre), init(f, setup), loop(f, wide), rest(f, tail);
        // Keep the original loop for short, overlapping or very large
        // spans and for the final zero to seven pairs.
        Inst* end = ib.make(Op::And, Ty::I64, {c.bound, ib.constant(Ty::I64, -8)});
        Inst* bytes = plus(ib, c.bound, c.bound);
        Inst* safe = ib.cmp(Op::Uge, end, ib.constant(Ty::I64, 8));
        auto require = [&](Inst* ok) { safe = ib.make(Op::And, Ty::I32, {safe, ok}); };
        require(ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I64, INT32_MAX)));
        for (Inst* p : dst) require(separate(ib, src, bytes, p, bytes));
        require(separate(ib, dst[0], bytes, dst[1], bytes));
        ib.end(safe, setup, c.body);
        setup->preds = {c.pre};
        auto halves = [&](u32 value) {
            return WordLoops::splat(init, init.constant(Ty::I32, value * 65537u));
        };
        Inst *mask = halves(255), *offset = halves(bias);
        Inst* i = loop.make(Op::Phi, Ty::I64, {init.constant(Ty::I64, 0)});
        init.branch(nullptr, wide);
        Inst* pos = plus(loop, i, i);
        Inst* raw = loop.load(Ty::V128, Ty::V128, plus(loop, src, pos));
        raw->set_align(1);
        auto op = [&](Op kind, Inst* l, Inst* r) {
            Inst* v = loop.make(kind, Ty::V128, {l, r});
            v->mem = Ty::I16;
            return v;
        };
        for (int k = 0; k < 2; ++k) {
            Inst* v = k ? op(Op::Shr, raw, loop.constant(Ty::I32, 8)) : op(Op::And, raw, mask);
            if (shift) v = op(Op::Shl, v, loop.constant(Ty::I32, shift));
            if (bias) v = op(Op::Add, v, offset);
            loop.store(Ty::V128, plus(loop, dst[k], pos), v)->set_align(1);
        }
        Inst* next = loop.offset(i, 8);
        add_operand(i, next);
        loop.branch(loop.cmp(Op::Ult, next, end), wide, tail);
        rest.branch(rest.cmp(Op::Ult, end, c.bound), c.body, c.exit);
        add_operand(c.iv, end);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) verify(f), verify_dominance(f, "split bytes");
    }
};

inline void lower(Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (p.match(f, b)) p.emit(f);
    }
}
} // namespace Ftl::Backend::SplitBytes
