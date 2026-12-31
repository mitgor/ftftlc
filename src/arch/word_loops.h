// MIT License, see LICENSE
#pragma once
#include "ir/cfg.h"
#include "ir/util.h"

namespace Ftl::Backend::WordLoops {
using namespace IR;

inline bool rhs(Inst* v, Op op, i64 n) {
    return v->op == op && v->ops[1]->is_const(n);
}

// base + (uint64_t(index) << 2). Keep 32-bit subscript arithmetic
// distinct from 64-bit pointer arithmetic when testing for wrap.
inline Inst* index_of(Inst* addr) {
    if (addr->op != Op::Add || addr->ty != Ty::I64 || !rhs(addr->ops[1], Op::Shl, 2)) return nullptr;
    Inst* ext = addr->ops[1]->ops[0];
    return ext->op == Op::ZExt && ext->ops[0]->ty == Ty::I32 ? ext->ops[0] : nullptr;
}

enum class Kind { Window, Histogram, OrderedBytes, Rgba };

struct Plan {
    CountedLoop c{};
    Inst *src = nullptr, *dst = nullptr, *weights = nullptr;
    int taps = 0, shift = 0;
    i64 bias = 0;
    Vec<Inst*> memory;
    int budget = 64;

    bool word_load(Inst* i) const {
        return i->block == c.body && i->op == Op::Load && i->ty == Ty::I32 && i->mem == Ty::I32;
    }

    // Collect only a sum of products and an optional constant, modulo 2^32.
    // The sample and coefficient offsets must both form the sequence 0..K-1.
    bool sum(Inst* x, int depth) {
        if (--budget < 0 || depth > 20 || x->ty != Ty::I32) return false;
        if (x->is_const()) {
            bias = i32(u32(bias) + u32(x->imm));
            return true;
        }
        if (x->block != c.body) return false;
        if (x->op == Op::Add) return sum(x->ops[0], depth + 1) && sum(x->ops[1], depth + 1);
        if (x->op != Op::Mul || taps >= 16 || !word_load(x->ops[0]) || !word_load(x->ops[1])) return false;
        Inst *a = x->ops[0]->ops[0], *w = x->ops[1]->ops[0];
        Inst* idx = index_of(a);
        if (!idx || a->ops[0]->block == c.body || w->block == c.body) return false;
        if (taps == 0) {
            if (idx != c.iv) return false;
            src = a->ops[0];
            weights = w;
        } else if (a->ops[0] != src || !rhs(idx, Op::Add, taps) || idx->ops[0] != c.iv || !rhs(w, Op::Add, 4 * taps) ||
                   w->ops[0] != weights)
            return false;
        ++taps;
        return true;
    }

    // Match a channel of rounded source-over, without relying on range
    // metadata. Both products together are <= 65025, t + (t >> 8) <= 65407.
    static bool channel(Inst* sum, Inst* x, Inst* y, int k) {
        if (sum->op != Op::Add || !rhs(sum->ops[1], Op::Shr, 8)) return false;
        Inst* t = sum->ops[0];
        if (sum->ops[1]->ops[0] != t || !rhs(t, Op::Add, 128)) return false;
        Inst* products = t->ops[0];
        if (products->op != Op::Add) return false;
        Inst *a = products->ops[0], *b = products->ops[1];
        if (a->op != Op::Mul || b->op != Op::Mul) return false;
        Inst *alpha = a->ops[1], *inv = b->ops[1];
        if (!rhs(alpha, Op::Shr, 24) || alpha->ops[0] != x || inv->op != Op::Sub ||
            !inv->ops[0]->is_const(255) || inv->ops[1] != alpha) return false;
        auto component = [&](Inst* v, Inst* pixel) {
            if (!rhs(v, Op::And, 255)) return false;
            Inst* part = v->ops[0];
            return k ? rhs(part, Op::Shr, k) && part->ops[0] == pixel : part == pixel;
        };
        return component(a->ops[0], x) && component(b->ops[0], y);
    }

    bool rgba() {
        if (memory.size() != 3 || !word_load(memory[0]) || !word_load(memory[1])) return false;
        Inst *x = memory[0], *y = memory[1], *out = memory[2];
        if (index_of(x->ops[0]) != c.iv || index_of(out->ops[0]) != c.iv) return false;
        Inst* idx = index_of(y->ops[0]);
        if (!idx || idx->op != Op::Add || idx->ops[0] != c.iv || idx->ops[1] != c.bound) return false;
        src = x->ops[0]->ops[0];
        dst = out->ops[0]->ops[0];
        if (y->ops[0]->ops[0] != src || src->block == c.body || dst->block == c.body) return false;
        Inst* v = out->ops[1];
        if (v->op != Op::Or || v->ops[0]->op != Op::Or || !rhs(v->ops[1], Op::Shl, 16)) return false;
        Inst *lo = v->ops[0]->ops[0], *mid = v->ops[0]->ops[1], *hi = v->ops[1]->ops[0];
        return rhs(lo, Op::Or, -16777216) && rhs(lo->ops[0], Op::Shr, 8) && rhs(mid, Op::And, -256) &&
               rhs(hi, Op::Shr, 8) && channel(lo->ops[0]->ops[0], x, y, 0) &&
               channel(mid->ops[0], x, y, 8) && channel(hi->ops[0], x, y, 16);
    }

    bool window() {
        Inst* store = memory.back();
        if (index_of(store->ops[0]) != c.iv) return false;
        dst = store->ops[0]->ops[0];
        if (dst->block == c.body) return false;
        for (Inst* i : memory)
            if (i != store && !word_load(i)) return false;
        Inst* v = store->ops[1];
        if (v->op == Op::Shr && v->ops[1]->is_const()) {
            if (v->ops[1]->imm < 1 || v->ops[1]->imm > 31) return false;
            shift = int(v->ops[1]->imm);
            v = v->ops[0];
        }
        return sum(v, 0) && taps >= 2 && memory.size() == usize(2 * taps + 1);
    }

    // Merging whole banks is valid only when the program already writes
    // all 256 bins. Look before the vectorizer splits that initialization.
    bool cleared() const {
        if (c.pre->preds.size() != 1) return false;
        Block* guard = c.pre->preds[0];
        if (guard->preds.size() != 1) return false;
        Block* fill = guard->preds[0];
        // A varying base in the fill could make the final iteration's
        // pointer name a different array from the first iteration's.
        if (dst->block == fill) return false;
        CountedLoop z;
        if (!counted_loop(fill, z, counted_cmps, true, true) || z.exit != guard || z.step != 1 || z.iv->ty != Ty::I64 ||
            !z.start->is_const(0) || !z.bound->is_const(256))
            return false;
        for (Block* b : {guard, c.pre})
            for (Inst* i : b->insts)
                if (!is_pure(i->op) && i != b->terminator()) return false;
        bool found = false;
        for (Inst* i : fill->insts) {
            if (i->op == Op::Store) {
                Inst* addr = i->ops[0];
                if (found || i->mem != Ty::I32 || !i->ops[1]->is_const(0) || addr->op != Op::Add ||
                    addr->ops[0] != dst || !rhs(addr->ops[1], Op::Shl, 2) || addr->ops[1]->ops[0] != z.iv)
                    return false;
                found = true;
            } else if (i != z.iv && i != fill->terminator() && !is_pure(i->op))
                return false;
        }
        return found;
    }

    bool buckets() {
        if (memory.size() != 9) return false;
        Inst* word = memory[0];
        if (!word_load(word) || index_of(word->ops[0]) != c.iv) return false;
        src = word->ops[0]->ops[0];
        if (src->block == c.body) return false;
        for (int j = 0; j < 4; ++j) {
            Inst *load = memory[1 + 2 * j], *store = memory[2 + 2 * j];
            if (!word_load(load) || store->op != Op::Store || load->ops[0] != store->ops[0] ||
                !rhs(store->ops[1], Op::Add, 1) || store->ops[1]->ops[0] != load)
                return false;
            Inst* addr = load->ops[0];
            Inst* idx = index_of(addr);
            if (!idx) return false;
            if (!j) dst = addr->ops[0];
            if (addr->ops[0] != dst || dst->block == c.body) return false;
            if (j < 3) {
                if (!rhs(idx, Op::And, 255)) return false;
                idx = idx->ops[0];
            }
            if (j) {
                if (!rhs(idx, Op::Shr, 8 * j) || idx->ops[0] != word) return false;
            } else if (idx != word)
                return false;
        }
        return true;
    }

    bool match(Function& f, Block* b, Kind kind) {
        if (!counted_loop(b, c) || c.cmp->op != Op::Ult || c.iv->ty != Ty::I32 || c.bound->ty != Ty::I32 ||
            c.step != 1 || !c.start->is_const(0) || b->count_leading(Op::Phi) != 1 || c.exit->count_leading(Op::Phi) ||
            c.pre->terminator()->op != Op::Br)
            return false;
        for (Inst* i : b->insts) {
            if (i->op == Op::Load || i->op == Op::Store) {
                if (i->mem != Ty::I32) return false;
                memory.push_back(i);
            } else if (i != c.iv && i != b->terminator() && !is_pure(i->op))
                return false;
        }
        if (memory.empty() || memory.back()->op != Op::Store) return false;
        if (kind == Kind::Rgba) {
            if (!rgba()) return false;
        } else if (kind == Kind::Window) {
            if (!window()) return false;
        } else {
            // Ordered byte updates preserve the exact footprint. The banked
            // variant needs proof that the full destination is writable.
            if (!buckets() || (kind == Kind::Histogram && !cleared())) return false;
        }
        // The wide path can bypass the scalar body, so no loop-defined
        // values may escape, even through less obvious uses after the exit.
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b) return false;
        return true;
    }
};

} // namespace Ftl::Backend::WordLoops
