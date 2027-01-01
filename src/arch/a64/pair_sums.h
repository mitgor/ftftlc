// MIT License, see LICENSE
#pragma once
#include "ir/builder.h"
#include "ir/cfg.h"
#include "ir/passes.h"
#include "ir/neon_vops.h"

namespace Ftl::Backend::PairSums {
using namespace IR;

constexpr i64 mul4s = neon_vop(true, 0, 27);
constexpr i64 add4s = neon_vop(false, 0, 26);

// Match the exact FP32 tree (x0 + x1) + (x2 + x3). No reassociation.
inline Inst* source(Inst* sum) {
    Inst* vector = nullptr;
    for (int k = 0; k < 4; ++k) {
        Inst* pair = sum->ops[k / 2];
        if (pair->op != Op::FAdd || pair->ty != Ty::F32) return nullptr;
        Inst* x = pair->ops[k % 2];
        if (x->op != Op::Bitcast || x->ty != Ty::F32) return nullptr;
        Inst* pick = x->ops[0];
        i64 extract = i64(VToIntKind::Extract) | k << 8 | 4 << 16;
        if (pick->op != Op::VToInt || pick->ty != Ty::I32 ||
            (pick->imm != extract && !(k == 0 && pick->imm == i64(VToIntKind::Low32))))
            return nullptr;
        if (!k) vector = pick->ops[0];
        if (vector->ty != Ty::V128 || pick->ops[0] != vector) return nullptr;
    }
    return vector;
}

// Issue both independent multiplies before the first dependent add.
// The second multiply uses only the earlier unzip and the shared factor.
inline void group_products(Block* b) {
    auto& seq = b->insts;
    for (usize k = 0; k + 4 < seq.size(); ++k) {
        auto bin = [](Inst* i, i64 enc) { return i->op == Op::VOp && i->imm == enc && i->ops.size() == 2; };
        Inst *lo = seq[k], *hi = seq[k + 1], *x = seq[k + 2], *sum = seq[k + 3], *y = seq[k + 4];
        if (!bin(lo, neon_vop_permute(2, 1)) || !bin(hi, neon_vop_permute(2, 5)) || !bin(x, mul4s) || !bin(y, mul4s) ||
            !bin(sum, add4s))
            continue;
        if (sum->ops[1] != x && sum->ops[0] != x) continue;
        if (x->ops[0] != lo || y->ops[0] != hi || x->ops[1] != y->ops[1]) continue;
        swap(seq[k + 3], seq[k + 4]);
        b->edited();
    }
}

inline Inst* pair_add(IRBuilder& ib, Inst* x, Inst* y) {
    Inst* sum = ib.make(Op::VOp, Ty::V128, {x, y});
    sum->imm = neon_vop(true, 0, 26); // FADDP Vd.4S, Vn.4S, Vm.4S
    return sum;
}

// Transfer two FP32 results with one unaligned store. LowF64 only
// reinterprets the low bits and never converts the FP32 values.
inline void store_low_pair(IRBuilder& ib, Inst* first, Inst* sums) {
    Inst* both = ib.make(Op::VToInt, Ty::F64, {sums});
    both->imm = i64(VToIntKind::LowF64);
    first->mem = Ty::F64;
    first->tbaa = 0;
    first->set_align(1);
    set_operand(first, 1, both);
}

inline bool combine(Function& f, Inst* i, Inst* j) {
    Block* b = i->block;
    if (b != j->block) return false;
    Inst* x = source(i);
    Inst* y = source(j);
    Inst* first = nullptr;
    for (usize k = b->index_of(i) + 1; k < b->insts.size(); ++k) {
        Inst* u = b->insts[k];
        if (u == y || u->op == Op::Load) return false;
        if (!has_side_effects(u->op)) continue;
        if (u->op != Op::Store || u->mem != Ty::F32) return false;
        if (!first) {
            if (u->ops[1] != i) return false;
            first = u;
            continue;
        }
        Inst* addr = u->ops[0];
        if (u->ops[1] != j || addr->op != Op::Add || addr->ops[0] != first->ops[0] || !addr->ops[1]->is_const(4))
            return false;
        auto ib = IRBuilder(f).before(first);
        Inst* halves = pair_add(ib, x, y);
        store_low_pair(ib, first, pair_add(ib, halves, halves));
        b->erase_inst(u);
        return true;
    }
    return false;
}

// A descending dot product visits two adjacent complex samples in the
// opposite order from a vector load. Duplicate each tap across its I/Q
// pair and reverse the pairs with one byte shuffle per loaded vector.
// Both masks are loop invariant and shared by all matches in the function.
struct TapMasks {
    Inst *lo = nullptr, *hi = nullptr;

    void prepare(const Module& m, Function& f) {
        if (lo) return;
        auto init = IRBuilder(f).before_terminator(f.blocks.front());
        auto mask = [&](int start) {
            u8 indices[16];
            for (int k = 0; k < 16; ++k) indices[k] = u8(start + (k < 8 ? 4 : 0) + (k & 3));
            Inst* v = init.make(Op::VConst, Ty::V128);
            v->imm = pool_constant(m, f, indices, sizeof indices);
            return v;
        };
        lo = mask(0); // taps 1, 1, 0, 0
        hi = mask(8); // taps 3, 3, 2, 2
    }
};

// Match two four-lane dot products with common, forward coefficients
// and descending interleaved samples. Keep each lane's addition chain.
struct Dot {
    Block* b;
    Inst *taps = nullptr, *samples = nullptr, *local[2] = {};
    Vec<Inst*> seeds;
    Vec<Inst*> stores;
    int groups = 0;

    static bool is(Inst* v, Op op) { return v->ty == Ty::F32 && v->op == op; }

    bool match(Function& f) {
        // Four zeroing stores to two private arrays, eight completed
        // lane stores, then the two adjacent output stores.
        for (int k = 0; k < 4; ++k) {
            Inst* i = b->insts[k];
            if (i->op != Op::Store || i->mem != Ty::I64 || !i->ops[1]->is_const(0)) return false;
        }
        for (Inst* i : b->insts) {
            if (i->op == Op::Load && stores.size() >= 12) return false;
            if (i->op == Op::Store) {
                if (stores.size() == 14 || (stores.size() >= 4 && i->mem != Ty::F32)) return false;
                stores.push_back(i);
            } else if (has_side_effects(i->op) && !is_terminator(i->op))
                return false;
        }
        if (stores.size() != 14) return false;
        Inst* q = stores[13]->ops[0];
        if (q->op != Op::Add || q->ops[0] != stores[12]->ops[0] || !q->ops[1]->is_const(4)) return false;
        for (int side = 0; side < 2; ++side) {
            Inst* root = stores[12 + side]->ops[1];
            if (!is(root, Op::FAdd) || root->block != b) return false;
            for (int lane = 0; lane < 4; ++lane) {
                Inst* pair = root->ops[lane / 2];
                if (!is(pair, Op::FAdd) || pair->block != b) return false;
                Inst* v = pair->ops[lane % 2];
                Inst* st = stores[4 + 2 * lane + side];
                if (st->ops[1] != v) return false;
                Vec<Inst*> chain;
                while (is(v, Op::FAdd) && v->block == b && chain.size() < 32) {
                    Inst* prod = v->ops[1];
                    if (!is(prod, Op::FMul) || prod->block != b) return false;
                    chain.push_back(prod);
                    v = v->ops[0];
                }
                if (!is(v, Op::Load) || v->mem != Ty::F32 || v->block != b || v->ops[0] != st->ops[0]) return false;
                auto [base, off] = base_offset(v->ops[0]);
                if (!lane) local[side] = base;
                if (base != local[side] || base->op != Op::Alloca || off != 4 * lane) return false;
                seeds.push_back(v);
                if (!groups) groups = int(chain.size());
                if (groups < 2 || groups != int(chain.size())) return false;
                for (int j = 0; j < groups; ++j) {
                    Inst* prod = chain[groups - 1 - j];
                    Inst *c = prod->ops[0], *x = prod->ops[1];
                    if (!is(c, Op::Load) || !is(x, Op::Load) || c->mem != Ty::F32 || x->mem != Ty::F32 ||
                        c->block != b || x->block != b)
                        return false;
                    auto [cp, co] = base_offset(c->ops[0]);
                    auto [xp, xo] = base_offset(x->ops[0]);
                    if (!taps) taps = cp, samples = xp;
                    int at = 4 * j + lane;
                    if (cp != taps || xp != samples || co != 4 * at || xo != -8 * at + 4 * side) return false;
                }
            }
        }
        if (local[0] == local[1] || local[0] == taps || local[1] == taps || local[0] == samples || local[1] == samples)
            return false;
        for (int side = 0; side < 2; ++side)
            for (int k = 0; k < 2; ++k) {
                auto [base, off] = base_offset(stores[side * 2 + k]->ops[0]);
                if (base != local[side] || off != (1 - k) * 8) return false;
            }
        // The temporary arrays may have no observers other than these
        // eight seed loads. In particular no pointer may escape.
        UseLists uses;
        uses.build(f);
        for (int side = 0; side < 2; ++side) {
            Vec<Inst*> ptrs{local[side]};
            for (usize k = 0; k < ptrs.size(); ++k)
                for (Inst* u : uses.of(ptrs[k])) {
                    if (u->op == Op::Add && u->ops[0] == ptrs[k] && u->ops[1]->is_const())
                        ptrs.push_back(u);
                    else if (u->op == Op::Store && u->ops[0] == ptrs[k] && u->ops[1] != ptrs[k] &&
                             contains(stores, u) && u != stores[12] && u != stores[13])
                        continue;
                    else if (u->op == Op::Load && contains(seeds, u) && b->index_of(u) < b->index_of(stores[4]))
                        continue;
                    else
                        return false;
                }
        }
        return true;
    }

    // Fold the float element size into the stride of an indexed tap
    // bank. With a sign-extended index the address fits one SMADDL.
    Inst* tap_base(IRBuilder& ib) const {
        if (taps->op != Op::Add || taps->ty != Ty::I64) return taps;
        Inst* scale = taps->ops[1];
        if (scale->op != Op::Shl || !scale->ops[1]->is_const(2)) return taps;
        Inst* mul = scale->ops[0];
        if (mul->op != Op::Mul || mul->ops[0]->op != Op::SExt || !mul->ops[1]->is_const()) return taps;
        i64 stride = mul->ops[1]->imm;
        if (stride < INT32_MIN / 4 || stride > INT32_MAX / 4) return taps;
        Inst* off = ib.make(Op::Mul, Ty::I64, {mul->ops[0], ib.constant(Ty::I64, stride * 4)});
        return ib.make(Op::Add, Ty::I64, {taps->ops[0], off});
    }

    void emit(Function& f, const TapMasks& masks) {
        auto ib = IRBuilder(f).before(stores[12]);
        Inst* coeffs = tap_base(ib);
        auto vec = [&](i64 op, Inst* x, Inst* y = nullptr) {
            Inst* v = y ? ib.make(Op::VOp, Ty::V128, {x, y}) : ib.make(Op::VOp, Ty::V128, {x});
            v->imm = op;
            return v;
        };
        auto load = [&](Inst* ptr, int off) {
            Inst* v = ib.load(Ty::V128, Ty::V128, ib.offset(ptr, off));
            v->set_align(1);
            return v;
        };
        Inst* zero = ib.make(Op::Splat, Ty::V128, {ib.constant(Ty::I32, 0)});
        zero->mem = Ty::I32;
        Inst* acc[2] = {zero, zero};
        constexpr i64 shuffle = 1 << vop_map_shift; // TBL
        for (int j = 0; j < groups; ++j) {
            Inst* c = load(coeffs, 16 * j);
            Inst* lower = load(samples, -32 * j - 24);
            Inst* upper = load(samples, -32 * j - 8);
            Inst* x = vec(shuffle, c, masks.lo);
            Inst* y = vec(shuffle, c, masks.hi);
            Inst* p = vec(mul4s, x, upper);
            Inst* q = vec(mul4s, y, lower);
            acc[0] = vec(add4s, acc[0], p);
            acc[1] = vec(add4s, acc[1], q);
        }
        // Treat each complex value as one 64-bit lane. Accumulators
        // hold pairs [1,0] and [3,2]. ZIP2 selects [0,2], ZIP1 [1,3].
        // Adding those in order produces [0+1,2+3]. Move the second
        // pair down for the final addition and keep only the low I/Q.
        Inst* even = vec(neon_vop_permute(3, 7), acc[0], acc[1]);
        Inst* odd = vec(neon_vop_permute(3, 3), acc[0], acc[1]);
        Inst* halves = vec(add4s, even, odd);
        constexpr i64 rotate = 0x0F | 2 << vop_map_shift | vop_has_imm | i64{8} << vop_imm_shift;
        Inst* swapped = vec(rotate, halves, halves); // EXT #8
        store_low_pair(ib, stores[12], vec(add4s, halves, swapped));
        for (int k = 4; k < 14; ++k)
            if (k != 12) b->erase_inst(stores[k]);
        eliminate_dead_code(f);
        for (Inst* i : b->insts)
            if (i->op == Op::Load && contains(seeds, i)) return;
        for (int k = 0; k < 4; ++k) b->erase_inst(stores[k]);
        eliminate_dead_code(f);
    }
};

inline void lower(const Module& m, Function& f) {
    TapMasks masks;
    for (Block* b : f.blocks) {
        if (b == f.blocks.front() || b->insts.size() < 4 || b->insts.front()->op != Op::Store) continue;
        Dot dot{b};
        if (dot.match(f)) {
            masks.prepare(m, f);
            dot.emit(f, masks);
        }
    }
    Vec<Inst*> sums;
    for (Inst* i : insts_of(f))
        if (i->op == Op::FAdd && i->ty == Ty::F32 && source(i)) sums.push_back(i);
    Block* last = nullptr;
    for (usize k = 0; k < sums.size(); ++k) {
        Inst* i = sums[k];
        if (last != i->block) group_products(last = i->block);
        if (k + 1 < sums.size() && combine(f, i, sums[k + 1])) {
            ++k;
            continue;
        }
        auto ib = IRBuilder(f).before(i);
        Inst* x = source(i);
        Inst* halves = pair_add(ib, x, x);
        i->set_op(Op::VToInt);
        set_operands(i, {pair_add(ib, halves, halves)});
        set_imm(i, i64(VToIntKind::LowF32));
    }
    if (!sums.empty()) eliminate_dead_code(f);
}
} // namespace Ftl::Backend::PairSums
