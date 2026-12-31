// MIT License, see LICENSE
#pragma once

#include "arch/rgba.h"

namespace Ftl::Backend::ByteWindows {
using namespace IR;
using WordLoops::rhs;
using WordLoops::plus;
using WordLoops::bytes;
using WordLoops::separate;
using WordLoops::index_of;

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
    struct Row { Inst* base; i64 lo, hi; };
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
        if (off < -128 || off > 128 || addr->op != Op::Add || addr->ops[1] != c.iv || addr->ops[0]->block == c.body) return 129;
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
            b->count_leading(Op::Phi) != 2) return false;
        count = const_span(c.start, c.bound);
        if (count < 16 || count > 65536) return false;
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
            } else if (i->op != Op::Phi && i != b->terminator() && !is_pure(i->op)) return false;
        }
        if (stores.size() != 2 || loads < 2 || loads > 12 || index_of(stores[0]->ops[0]) != cursor) return false;
        dst = stores[0]->ops[0]->ops[0];
        Inst* second = index_of(stores[1]->ops[0]);
        if (dst->block == b || !second || stores[1]->ops[0]->ops[0] != dst || !rhs(second, Op::Add, 1)
            || second->ops[0] != cursor) return false;
        for (Inst* store : stores)
            if (weight(store->ops[1], 0) > 128) return false;
        return rows.size() <= 4;
    }

    void emit(Function& f) {
        // Leave 1..8 scalar iterations so every exit value still comes from
        // the original loop. Guard each input row once, including its halo.
        i64 n = (count - 1) & ~i64(7);
        Block* wide = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide);
        Inst* start = cursor->ops[c.pre_idx];
        Inst* out = plus(init, dst, bytes(init, start));
        Inst* safe = init.cmp(Op::Ule, start, init.constant(Ty::I32, -2 * n));
        for (auto row : rows) {
            Inst* p = init.offset(row.base, c.start->imm + row.lo);
            Inst* apart = separate(init, p, init.constant(Ty::I64, n + row.hi - row.lo), out, init.constant(Ty::I64, 8 * n));
            safe = init.make(Op::And, Ty::I32, {safe, apart});
        }
        Inst* last = init.constant(Ty::I64, c.start->imm + n);
        Inst* after = init.make(Op::Add, Ty::I32, {start, init.constant(Ty::I32, 2 * n)});
        init.end(safe, wide, c.body);
        wide->preds = {c.pre, wide};
        Inst* j = loop.make(Op::Phi, Ty::I64, {c.start});
        Inst* p = loop.make(Op::Phi, Ty::I64, {out});
        ValueMap made;
        auto lanes = [&](auto&& self, Inst* x) -> Inst* {
            if (Inst* r = made.find(x)) return r;
            Inst* v;
            if (x->op == Op::Load) {
                auto [addr, off] = base_offset(x->ops[0]);
                Inst* ptr = loop.offset(plus(loop, addr->ops[0], j), off);
                // Load exactly eight bytes into a D register, with no FP arithmetic.
                Inst* word = loop.load(Ty::F64, Ty::F64, ptr);
                word->set_align(1);
                Inst* low = loop.make(Op::Splat, Ty::V128, {word});
                low->mem = Ty::F64, low->imm = splat_low_any;
                v = vec(loop, x86_vop_pmovx_xmm(false, 0), {low}, Ty::I16);
            } else {
                Inst* a = self(self, x->ops[0]);
                Inst* b = x->op == Op::Shl ? loop.constant(Ty::I32, x->ops[1]->imm) : self(self, x->ops[1]);
                v = loop.make(x->op, Ty::V128, {a, b});
                v->mem = Ty::I16;
            }
            made.set(x, v);
            return v;
        };
        Inst* a = lanes(lanes, stores[0]->ops[1]);
        Inst* b = lanes(lanes, stores[1]->ops[1]);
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
        c.body->preds.push_back(wide);
        add_operand(c.iv, last);
        add_operand(cursor, after);
    }
};

// Combine four independent dot products or SADs into one word-vector store.
// Pairwise adds form [sum0, sum1, sum2, sum3] entirely in SIMD registers.
struct Dots {
    CountedLoop c{};
    Inst *src, *dst;
    i64 enc, gap;
    int stride;
    bool sad;
    i64 capacity = 0;

    bool match(const Module& m, Function& f, Block* b) {
        if (!a64_dotprod || !counted_loop(b, c) || c.pre->terminator()->op != Op::Br || c.cmp->op != Op::Ult ||
            c.step != 1 || !c.start->is_const(0) || c.iv->ty != Ty::I32 || b->count_leading(Op::Phi) != 1 ||
            c.exit->count_leading(Op::Phi)) return false;
        Inst* store = nullptr;
        int loads = 0;
        for (Inst* i : b->insts) {
            if (i->op == Op::Store) {
                if (store || i->mem != Ty::I32 || index_of(i->ops[0]) != c.iv) return false;
                store = i;
            } else if (i->op == Op::Load) {
                if (store || i->mem != Ty::V128 || ++loads > 32) return false;
            } else if (i != c.iv && i != b->terminator() && !is_pure(i->op)) return false;
        }
        if (!store || loads < 2 || !std::has_single_bit(u32(loads))) return false;
        dst = store->ops[0]->ops[0];
        Inst* v = store->ops[1];
        if (dst->block == b || v->op != Op::VToInt || v->imm != i64(VToIntKind::Low32)) return false;
        Inst* sum = v->ops[0];
        if (sum->op != Op::VOp || sum->imm != neon_sum_words) return false;
        Inst* dot = sum->ops[0];
        if (dot->op != Op::VOp || dot->ops.size() != 3) return false;
        enc = dot->imm;
        if (enc != neon_byte_dot(false) && enc != neon_byte_dot(true)) return false;
        constexpr i64 abd = neon_vop(true, 0, neon_abs_diff);
        sad = dot->ops[1]->op == Op::VOp && dot->ops[1]->imm == abd;
        if (sad ? enc != neon_byte_dot(true) : loads > 8) return false;
        stride = loads * 8;
        Inst* base = nullptr;
        for (int off = stride - 16; off >= 0; off -= 16) {
            if (dot->op != Op::VOp || dot->imm != enc || dot->ops.size() != 3) return false;
            Inst *a = dot->ops[1], *d = dot->ops[2];
            if (sad) {
                // UDOT(UABD(x, y), ones) sums unsigned absolute differences.
                if (a->op != Op::VOp || a->imm != abd || d->op != Op::Splat || d->imm != 0 ||
                    !d->ops[0]->is_const(0x0101010101010101LL)) return false;
                d = a->ops[1];
                a = a->ops[0];
            }
            if (a->op != Op::Load || d->op != Op::Load || a->block != b || d->block != b) return false;
            auto [x, xo] = base_offset(a->ops[0]);
            auto [y, yo] = base_offset(d->ops[0]);
            if (x != y || xo != off || yo < 0 || yo > INT32_MAX) return false;
            if (!base) base = x, gap = yo - off;
            if (x != base || yo != gap + off) return false;
            dot = dot->ops[0];
        }
        if (dot->op != Op::Splat || !dot->ops[0]->is_const(0) || dot->imm != 0 || base->op != Op::Add ||
            base->ops[1]->op != Op::ZExt) return false;
        Inst* scale = base->ops[1]->ops[0];
        if (!rhs(scale, Op::Shl, std::countr_zero(u32(stride))) || scale->ops[0] != c.iv) return false;
        src = base->ops[0];
        if (src->block == b || scale->ty != Ty::I32 || c.bound->ty != Ty::I32) return false;
        // Inlined callers often pass distinct arrays. One block-count check
        // then proves both planes and the output stay inside their objects.
        if (src->op == Op::GlobalAddr && dst->op == Op::GlobalAddr && src->imm != dst->imm &&
            usize(src->imm) < m.globals.size() && usize(dst->imm) < m.globals.size()) {
            const Global &in = m.globals[src->imm], &out = m.globals[dst->imm];
            if (!in.tls && !out.tls && gap >= 0 && gap < in.size)
                capacity = min((i64(in.size) - gap) / stride, i64(out.size) / 4);
        }
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b) return false;
        return true;
    }

    void emit(Function& f) {
        Block *wide = f.new_block(), *tail = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide), rest(f, tail);
        // For large distinct arrays amortize pointer updates across two
        // paired stores. Keep the smaller threshold for unknown buffers.
        const int group = stride > 32 ? 4 : capacity >= 16 ? 16 : 8;
        Inst* end = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -group)});
        Inst* safe = init.cmp(Op::Uge, c.bound, init.constant(Ty::I32, group));
        auto require = [&](Inst* test) { safe = init.make(Op::And, Ty::I32, {safe, test}); };
        Inst* second = init.offset(src, gap);
        if (capacity) {
            // Reuse a dominating unsigned length check when present.
            bool bounded = entry_decides(c.pre, true, [&](const Inst* g, bool taken) {
                if (g->op != (taken ? Op::Ule : Op::Ugt) || g->ops[0] != c.bound ||
                    !g->ops[1]->is_const()) return -1;
                return u32(g->ops[1]->imm) <= capacity ? 1 : -1;
            });
            if (!bounded) require(init.cmp(Op::Ule, c.bound, init.constant(Ty::I32, capacity)));
        } else {
            Inst* n = init.make(Op::ZExt, Ty::I64, {c.bound});
            Inst* size = init.make(Op::Mul, Ty::I64, {n, init.constant(Ty::I64, stride)});
            require(init.cmp(Op::Ule, size, init.constant(Ty::I64, i64{1} << 32)));
            for (Inst* p : {src, second}) require(separate(init, p, size, dst, bytes(init, c.bound)));
        }
        Inst* ones = nullptr;
        if (sad) {
            ones = init.make(Op::Splat, Ty::V128, {init.constant(Ty::I64, 0x0101010101010101LL)});
            ones->mem = Ty::I64;
        }
        Inst* limit = plus(init, dst, bytes(init, end));
        init.end(safe, wide, c.body);
        wide->preds = {c.pre, wide};
        Inst* a = loop.make(Op::Phi, Ty::I64, {src});
        Inst* b = loop.make(Op::Phi, Ty::I64, {second});
        Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
        auto load = [&](Inst* plane, int offset) {
            Inst* x = loop.load(Ty::V128, Ty::V128, loop.offset(plane, offset));
            x->set_align(1);
            return x;
        };
        auto pairs = [&](Inst* x, Inst* y) { return vec(loop, neon_vop(false, 2, 23), {x, y}, Ty::I32); }; // ADDP.4S
        // Keep adjacent loads together on both planes for LDP. Alternate
        // halves of long SADs between two independent UDOT chains.
        const bool split = sad && stride >= 64;
        const int batch = min(stride / 16, 2);
        Inst* results[4];
        for (int j = 0; j < group; j += 4) {
            Inst* acc[4];
            for (Inst*& v : acc) v = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
            for (int k = 0; k < 4; ++k) {
                Inst* other = split ? WordLoops::splat(loop, loop.constant(Ty::I32, 0)) : nullptr;
                for (int t = 0; t < stride; t += 16 * batch) {
                    int at = (j + k) * stride + t;
                    Inst *x[2], *y[2];
                    for (int u = 0; u < batch; ++u) x[u] = load(a, at + 16 * u);
                    for (int u = 0; u < batch; ++u) y[u] = load(b, at + 16 * u);
                    for (int u = 0; u < batch; ++u) {
                        if (sad) {
                            x[u] = vec(loop, neon_vop(true, 0, neon_abs_diff), {x[u], y[u]}, Ty::I8);
                            y[u] = ones;
                        }
                        Inst*& chain = split && u ? other : acc[k];
                        chain = vec(loop, enc, {chain, x[u], y[u]}, Ty::I32);
                    }
                }
                if (split) {
                    acc[k] = loop.make(Op::Add, Ty::V128, {acc[k], other});
                    acc[k]->mem = Ty::I32;
                }
            }
            results[j / 4] = pairs(pairs(acc[0], acc[1]), pairs(acc[2], acc[3]));
        }
        // The guard proves the stores can wait until all inputs are read.
        for (int i = 0; i < group / 4; ++i)
            loop.store(Ty::V128, loop.offset(out, 16 * i), results[i])->set_align(1);
        add_operand(a, loop.offset(a, group * stride));
        add_operand(b, loop.offset(b, group * stride));
        Inst* next = loop.offset(out, 4 * group);
        add_operand(out, next);
        loop.end(loop.cmp(Op::Ne, next, limit), wide, tail);
        tail->preds = {wide};
        rest.branch(rest.cmp(Op::Ult, end, c.bound), c.body, c.exit);
        add_operand(c.iv, end);
    }
};

inline void lower(const Module& m, Function& f) {
    if (f.blocks.size() < 3) return;
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        if (b->preds.size() != 2 || b->succs.size() != 2 || b->succs[0] != b) continue;
        Window w;
        Dots d;
        if (w.match(b)) w.emit(f);
        else if (d.match(m, f, b)) d.emit(f);
        else continue;
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "byte windows");
        }
    }
}
} // namespace Ftl::Backend::ByteWindows
