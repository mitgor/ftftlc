// MIT License, see LICENSE
#pragma once

#include "ir/builder.h"
#include "ir/cfg.h"
#include "ir/neon_vops.h"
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

enum class Kind { Window, Histogram };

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
        if (kind == Kind::Histogram) {
            if (!buckets() || !cleared()) return false;
        } else if (!window())
            return false;
        // The wide path can bypass the scalar body, so no loop-defined
        // values may escape, even through less obvious uses after the exit.
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b) return false;
        return true;
    }
};

inline Inst* bytes(IRBuilder& ib, Inst* words) {
    return ib.make(Op::Shl, Ty::I64, {ib.make(Op::ZExt, Ty::I64, {words}), ib.constant(Ty::I64, 2)});
}

inline Inst* plus(IRBuilder& ib, Inst* base, Inst* delta) {
    return ib.make(Op::Add, Ty::I64, {base, delta});
}

// Compare canonical byte ranges, including the last window's right edge.
// Mask top-byte tags for the test only. Lengths are bounded by 32-bit counts.
inline Inst* separate(IRBuilder& ib, Inst* a, Inst* n, Inst* b, Inst* m) {
    Inst* mask = ib.constant(Ty::I64, 0x00ffffffffffffffLL);
    a = ib.make(Op::And, Ty::I64, {a, mask});
    b = ib.make(Op::And, Ty::I64, {b, mask});
    Inst* left = ib.cmp(Op::Ule, plus(ib, a, n), b);
    Inst* right = ib.cmp(Op::Ule, plus(ib, b, m), a);
    return ib.make(Op::Or, Ty::I32, {left, right});
}

inline Inst* splat(IRBuilder& ib, Inst* s) {
    Inst* v = ib.make(Op::Splat, Ty::V128, {s});
    v->mem = Ty::I32;
    return v;
}

constexpr int groups = 4;
inline void vectors(const Plan& p, IRBuilder& setup, IRBuilder& loop, Inst* base, Inst* out) {
    Inst *coeff[16], *acc[groups] = {};
    int packed = p.taps & ~3;
    for (int k = 0; k < packed; k += 4) {
        Inst* block = setup.load(Ty::V128, Ty::V128, setup.offset(p.weights, 4 * k));
        block->set_align(1);
        for (int j = 0; j < 4; ++j) coeff[k + j] = block;
    }
    for (int k = packed; k < p.taps; ++k)
        coeff[k] = splat(setup, setup.load(Ty::I32, Ty::I32, setup.offset(p.weights, 4 * k)));
    Inst* bias = p.bias ? splat(setup, setup.constant(Ty::I32, p.bias)) : nullptr;
    // Visit windows in order of their input addresses. A load at offset t
    // feeds every accumulator j whose tap t-4*j is in range.
    for (int t = 0; t < p.taps + 4 * (groups - 1); ++t) {
        Inst* v = nullptr;
        for (int j = 0; j < groups; ++j) {
            int k = t - 4 * j;
            if (k < 0 || k >= p.taps) continue;
            if (!v) {
                v = loop.load(Ty::V128, Ty::V128, loop.offset(base, 4 * t));
                v->set_align(1);
            }
            if (!k) {
                acc[j] = loop.make(Op::VOp, Ty::V128, {v, coeff[k]});
                acc[j]->imm = packed ? neon_word_product(false, 0) : neon_vop(false, 2, 19); // MUL.4S
            } else {
                acc[j] = loop.make(Op::VOp, Ty::V128, {acc[j], v, coeff[k]});
                acc[j]->imm = k < packed ? neon_word_product(true, k & 3) : neon_vop_mla(2);
            }
        }
    }
    for (int j = 0; j < groups; ++j) {
        Inst* v = acc[j];
        if (bias) {
            v = loop.make(Op::Add, Ty::V128, {v, bias});
            v->mem = Ty::I32;
        }
        if (p.shift) {
            v = loop.make(Op::Shr, Ty::V128, {v, loop.constant(Ty::I32, p.shift)});
            v->mem = Ty::I32;
        }
        loop.store(Ty::V128, loop.offset(out, 16 * j), v)->set_align(1);
    }
}

// Interleave byte positions across independent 32-bit counters. The guard
// makes the input invariant, and the sum modulo 2^32 is independent of order.
constexpr int banks = 4, batch = 8;
inline void increments(IRBuilder& loop, Inst* input, Inst** bins) {
    Inst* raw[batch / 2];
    for (int j = 0; j < batch / 2; ++j) {
        raw[j] = loop.load(Ty::I64, Ty::I64, loop.offset(input, 8 * j));
        raw[j]->set_align(1);
    }
    for (int i = 0; i < 4 * batch; ++i) {
        Inst* byte = raw[i / 8];
        if (i % 8) byte = loop.make(Op::Shr, Ty::I64, {byte, loop.constant(Ty::I64, 8 * (i % 8))});
        if (i % 8 != 7) byte = loop.make(Op::And, Ty::I64, {byte, loop.constant(Ty::I64, 255)});
        Inst* addr = plus(loop, bins[i % banks], loop.make(Op::Shl, Ty::I64, {byte, loop.constant(Ty::I64, 2)}));
        Inst* old = loop.load(Ty::I32, Ty::I32, addr);
        Inst* inc = loop.make(Op::Add, Ty::I32, {old, loop.constant(Ty::I32, 1)});
        loop.store(Ty::I32, addr, inc);
    }
}

inline void widen(Function& f, const Plan& p) {
    const auto& c = p.c;
    int step = p.taps ? 4 * groups : batch;
    Block *setup = f.new_block(), *wide = f.new_block(), *tail = f.new_block();
    c.pre->take_last();
    IRBuilder ib(f, c.pre), init(f, setup), loop(f, wide), rest(f, tail);
    Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
    // Avoid the bank setup and merge on small inputs.
    Inst* safe = ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, p.taps ? step : 512));
    Inst* size = bytes(ib, c.bound);
    if (p.taps) {
        // The last scalar index is (n - 1) + (taps - 1).
        Inst* valid = ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I32, -(p.taps - 1)));
        Inst* inputs = ib.offset(size, 4 * (p.taps - 1));
        Inst* a = separate(ib, p.src, inputs, p.dst, size);
        Inst* b = separate(ib, p.weights, ib.constant(Ty::I64, 4 * p.taps), p.dst, size);
        safe = ib.make(Op::And, Ty::I32, {safe, valid});
        safe = ib.make(Op::And, Ty::I32, {safe, ib.make(Op::And, Ty::I32, {a, b})});
    } else {
        Inst* disjoint = separate(ib, p.src, size, p.dst, ib.constant(Ty::I64, 1024));
        safe = ib.make(Op::And, Ty::I32, {safe, disjoint});
    }
    ib.end(safe, setup, c.body);
    setup->preds = {c.pre};

    Inst* i = loop.make(Op::Phi, Ty::I32, {init.constant(Ty::I32, 0)});
    Inst* delta = bytes(loop, i);
    Inst* base = plus(loop, p.src, delta);
    // Build the fast path only after proving disjoint ranges. Keep all
    // scalar instructions for overlapping buffers and the final remainder.
    Block* done = p.taps ? tail : f.new_block();
    Inst* bins[banks];
    if (p.taps) {
        vectors(p, init, loop, base, plus(loop, p.dst, delta));
        init.branch(nullptr, wide);
    } else {
        bins[0] = p.dst;
        Inst* slot = IRBuilder(f).at_index(f.blocks[0], 0).make(Op::Alloca, Ty::I64);
        slot->imm = 1024 * (banks - 1);
        slot->set_align(16);
        for (int j = 1; j < banks; ++j) bins[j] = init.offset(slot, 1024 * (j - 1));
        increments(loop, base, bins);
    }
    // Both paths share the scalar tail and the same original exit.
    Inst* next = loop.make(Op::Add, Ty::I32, {i, loop.constant(Ty::I32, step)});
    add_operand(i, next);
    loop.end(loop.cmp(Op::Ult, next, limit), wide, done);
    done->preds = {wide};
    if (!p.taps) {
        Inst* zero = splat(init, init.constant(Ty::I32, 0));
        Inst* start = init.constant(Ty::I64, 0);
        Block* clear = f.new_block();
        init.branch(nullptr, clear);
        for (Block* b : {clear, done}) {
            IRBuilder sub(f, b);
            Inst* off = sub.make(Op::Phi, Ty::I64, {start});
            Inst* ptr[banks];
            for (int j = b == clear ? 1 : 0; j < banks; ++j) ptr[j] = plus(sub, bins[j], off);
            if (b == clear) {
                for (int j = 1; j < banks; ++j)
                    for (int k = 0; k < 64; k += 16) sub.store(Ty::V128, sub.offset(ptr[j], k), zero);
            } else {
                // Keep adjacent vectors together for paired Q loads/stores.
                Inst* accum[4];
                for (int j = 0; j < banks; ++j)
                    for (int k = 0; k < 4; ++k) {
                        Inst* part = sub.load(Ty::V128, Ty::V128, sub.offset(ptr[j], 16 * k));
                        if (!j)
                            accum[k] = part;
                        else {
                            accum[k] = sub.make(Op::Add, Ty::V128, {accum[k], part});
                            accum[k]->mem = Ty::I32;
                        }
                    }
                for (int k = 0; k < 4; ++k) sub.store(Ty::V128, sub.offset(ptr[0], 16 * k), accum[k]);
            }
            Inst* bump = sub.offset(off, 64);
            add_operand(off, bump);
            sub.branch(sub.cmp(Op::Ult, bump, sub.constant(Ty::I64, 1024)), b, b == clear ? wide : tail);
        }
    }
    wide->preds.push_back(wide);
    rest.branch(rest.cmp(Op::Ult, next, c.bound), c.body, c.exit);
    add_operand(c.iv, next);
    compute_rpo(f);
    compute_dominators(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "word loops");
    }
}

inline void lower(Function& f, Kind kind) {
    if (f.blocks.size() < 3) return;
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (p.match(f, b, kind)) {
            widen(f, p);
            if (kind == Kind::Histogram) break; // Bound additional stack space per function.
        }
    }
}
} // namespace Ftl::Backend::WordLoops
