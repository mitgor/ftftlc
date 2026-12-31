// MIT License, see LICENSE
#pragma once

#include "arch/rgba.h"

namespace Ftl::Backend::ByteWindows {
using namespace IR;
using WordLoops::bytes;
using WordLoops::index_of;
using WordLoops::plus;
using WordLoops::rhs;
using WordLoops::separate;

inline Inst* vec(IRBuilder& ib, i64 enc, InitList<Inst*> ops, Ty lane) {
    Inst* v = ib.make(Op::VOp, Ty::V128, ops);
    v->imm = enc;
    v->mem = lane;
    return v;
}

// Two interleaved word results, each a bounded linear combination of
// unsigned bytes in sliding windows. Track the absolute sum of coefficients
// so all intermediate results, including differences, fit signed halfwords.
struct Window {
    CountedLoop c{};
    struct Row {
        Inst* base;
        i64 lo, hi;
    };
    Vec<Row> rows;
    Vec<Inst*> stores;
    Inst *cursor, *dst;
    i64 count;
    int budget = 64;

    int weight(Inst* x, int depth) {
        if (--budget < 0 || depth > 12 || x->ty != Ty::I32 || x->block != c.body) return 129;
        if (x->op == Op::Add || x->op == Op::Sub) {
            int left = weight(x->ops[0], depth + 1);
            return min(129, left + weight(x->ops[1], depth + 1));
        }
        if (x->op == Op::Shl && x->ops[1]->is_const() && u64(x->ops[1]->imm) < 8)
            return min(129, weight(x->ops[0], depth + 1) << x->ops[1]->imm);
        if (x->op != Op::Load || x->mem != Ty::I8 || x->mem_signed) return 129;
        auto [addr, off] = base_offset(x->ops[0]);
        if (off < -128 || off > 128 || addr->op != Op::Add || addr->ops[1] != c.iv || addr->ops[0]->block == c.body)
            return 129;
        for (Row& row : rows)
            if (row.base == addr->ops[0]) {
                row.lo = min(row.lo, off);
                row.hi = max(row.hi, off);
                return 1;
            }
        rows.push_back({addr->ops[0], off, off});
        return 1;
    }

    bool match(Block* b) {
        if (!counted_loop(b, c) || c.pre->terminator()->op != Op::Br || c.step != 1 || c.iv->ty != Ty::I64 ||
            !c.start->is_const() || !c.bound->is_const() || c.start->imm < 0 || c.bound->imm > INT32_MAX ||
            b->count_leading(Op::Phi) != 2)
            return false;
        count = const_span(c.start, c.bound);
        if (count < (target_has_x86_vector_ops ? 17 : 16) || count > 65536) return false;
        cursor = b->insts[b->insts[0] == c.iv ? 1 : 0];
        Inst* inc = cursor->ops[c.back_idx];
        if (cursor->ty != Ty::I32 || !rhs(inc, Op::Add, 2) || inc->ops[0] != cursor) return false;
        int loads = 0;
        for (Inst* i : b->insts) {
            if (i->op == Op::Store) {
                if (i->mem != Ty::I32) return false;
                stores.push_back(i);
            } else if (i->op == Op::Load) {
                if (i->mem != Ty::I8 || !stores.empty()) return false;
                ++loads;
            } else if (i->op != Op::Phi && i != b->terminator() && !is_pure(i->op))
                return false;
        }
        if (stores.size() != 2 || loads < 2 || loads > 12 || index_of(stores[0]->ops[0]) != cursor) return false;
        dst = stores[0]->ops[0]->ops[0];
        Inst* second = index_of(stores[1]->ops[0]);
        if (dst->block == b || !second || stores[1]->ops[0]->ops[0] != dst || !rhs(second, Op::Add, 1) ||
            second->ops[0] != cursor)
            return false;
        for (Inst* store : stores)
            if (weight(store->ops[1], 0) > 128) return false;
        return rows.size() <= 4;
    }

    void emit(Function& f) {
        // Preserve the scalar exit values. On AVX2 we can overlap the
        // last vector with its predecessor once all rows are disjoint
        // from the destination. One scalar iteration finishes the loop.
        constexpr bool avx = target_has_x86_vector_ops;
        i64 n = avx ? count - 1 : (count - 1) & ~i64(7);
        Block* wide = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide);
        Inst* start = cursor->ops[c.pre_idx];
        Inst* out = plus(init, dst, bytes(init, start));
        Inst* safe = init.cmp(Op::Ule, start, init.constant(Ty::I32, -2 * n));
        for (auto row : rows) {
            Inst* p = init.offset(row.base, c.start->imm + row.lo);
            Inst* apart =
                separate(init, p, init.constant(Ty::I64, n + row.hi - row.lo), out, init.constant(Ty::I64, 8 * n));
            safe = init.make(Op::And, Ty::I32, {safe, apart});
        }
        Inst* last = init.constant(Ty::I64, c.start->imm + n);
        Inst* stop = avx ? init.constant(Ty::I64, c.start->imm + n - 16) : nullptr;
        Inst* after = init.make(Op::Add, Ty::I32, {start, init.constant(Ty::I32, 2 * n)});
        init.end(safe, wide, c.body);
        wide->preds = {c.pre, wide};
        Inst* j = loop.make(Op::Phi, Ty::I64, {c.start});
        Inst* p;
        if constexpr (avx) {
            Inst* rel = loop.make(Op::Sub, Ty::I64, {j, c.start});
            p = plus(loop, out, loop.make(Op::Shl, Ty::I64, {rel, loop.constant(Ty::I64, 3)}));
        } else {
            p = loop.make(Op::Phi, Ty::I64, {out});
        }
        auto ymm = [&](i64 enc, InitList<Inst*> ops, Ty lane) {
            Inst* v = loop.make(Op::VOp, Ty::V256, ops);
            v->imm = enc;
            v->mem = lane;
            return v;
        };
        ValueMap made;
        auto lanes = [&](auto&& self, Inst* x) -> Inst* {
            if (Inst* r = made.find(x)) return r;
            Inst* v;
            if (x->op == Op::Load) {
                auto [addr, off] = base_offset(x->ops[0]);
                Inst* ptr = loop.offset(plus(loop, addr->ops[0], j), off);
                if constexpr (avx) {
                    Inst* bytes = loop.load(Ty::V128, Ty::V128, ptr);
                    bytes->set_align(1);
                    v = ymm(x86_vop_pmovx_ymm(false, 0), {bytes}, Ty::I16);
                } else {
                    // Load exactly eight bytes into a D register, with no FP arithmetic.
                    Inst* word = loop.load(Ty::F64, Ty::F64, ptr);
                    word->set_align(1);
                    Inst* low = loop.make(Op::Splat, Ty::V128, {word});
                    low->mem = Ty::F64, low->imm = splat_low_any;
                    v = vec(loop, x86_vop_pmovx_xmm(false, 0), {low}, Ty::I16);
                }
            } else {
                Inst* a = self(self, x->ops[0]);
                Inst* b = x->op == Op::Shl ? loop.constant(Ty::I32, x->ops[1]->imm) : self(self, x->ops[1]);
                v = loop.make(x->op, avx ? Ty::V256 : Ty::V128, {a, b});
                v->mem = Ty::I16;
            }
            made.set(x, v);
            return v;
        };
        Inst* a = lanes(lanes, stores[0]->ops[1]);
        Inst* b = lanes(lanes, stores[1]->ops[1]);
        if constexpr (avx) {
            // VPUNPCK works independently in each 128-bit half. Store
            // low and high groups at their original interleaved offsets.
            constexpr i64 flags = vop_l256 | vop_d256 | vop_x256 | vop_y256;
            for (int k = 0; k < 2; ++k) {
                Inst* z = ymm(flags | (k ? 0x69 : 0x61), {a, b}, Ty::I16);
                for (int h = 0; h < 2; ++h) {
                    Inst* half = vec(loop, h ? x86_vop_high128 : x86_vop_low128, {z}, Ty::I16);
                    Inst* words = ymm(x86_vop_pmovx_ymm(true, 3), {half}, Ty::I32);
                    loop.store(Ty::V256, loop.offset(p, 32 * k + 64 * h), words)->set_align(1);
                }
            }
            Inst* step = loop.offset(j, 16);
            add_operand(j, loop.make(Op::Select, Ty::I64, {loop.cmp(Op::Ult, step, stop), step, stop}));
            loop.end(loop.cmp(Op::Ult, j, stop), wide, c.body);
        } else {
            for (int k = 0; k < 2; ++k) {
                Inst* z = vec(loop, neon_vop_permute(1, k ? 7 : 3), {a, b}, Ty::I16);
                for (int h = 0; h < 2; ++h) {
                    i64 enc = h ? neon_vop_extend_high(false, 1) : x86_vop_pmovx_xmm(true, 3);
                    Inst* words = vec(loop, enc, {z}, Ty::I32);
                    loop.store(Ty::V128, loop.offset(p, 32 * k + 16 * h), words)->set_align(1);
                }
            }
            Inst* next = loop.offset(j, 8);
            add_operand(j, next);
            add_operand(p, loop.offset(p, 64));
            loop.end(loop.cmp(Op::Ult, next, last), wide, c.body);
        }
        c.body->preds.push_back(wide);
        add_operand(c.iv, last);
        add_operand(cursor, after);
    }
};

inline void lower_avx2(Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Window w{};
        if (b->in_handler || !w.match(b)) continue;
        w.emit(f);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "AVX2 byte windows");
        }
    }
}
} // namespace Ftl::Backend::ByteWindows
