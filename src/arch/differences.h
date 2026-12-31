// MIT License, see LICENSE
#pragma once
#include "arch/byte_window.h"

namespace Ftl::Backend::ByteWindows {
// Factor a pair of linear forms by matching opposite coefficient pairs.
// E.g. (+1,-1) and (-1,+1) need one widening difference for both outputs.
struct Differences {
    struct Term {
        Inst* load;
        int coeff[2];
        Inst* minus;
    };
    Vec<Term> terms;

    void collect(Inst* v, int output, int scale) {
        if (v->op == Op::Load) {
            for (Term& t : terms)
                if (t.load == v) {
                    t.coeff[output] += scale;
                    return;
                }
            Term t{v, {}, nullptr};
            t.coeff[output] = scale;
            terms.push_back(t);
        } else if (v->op == Op::Shl)
            collect(v->ops[0], output, scale * (1 << v->ops[1]->imm));
        else {
            collect(v->ops[0], output, scale);
            collect(v->ops[1], output, v->op == Op::Sub ? -scale : scale);
        }
    }

    bool match(Function& f, const Window& w) {
        const auto& c = w.c;
        if (w.count < 16 || w.count > 64 || c.body->in_handler || c.exit->preds.size() != 1 ||
            c.exit->count_leading(Op::Phi))
            return false;
        Inst* inc = w.cursor->ops[c.back_idx];
        for (Inst* i : insts_of(f))
            if (i->block != c.body)
                for (Inst* o : i->ops)
                    if (o->block == c.body && o != inc) return false;
        for (int k = 0; k < 2; ++k)
            collect(w.stores[k]->ops[1], k, 1);
        if (terms.size() > 12) return false;
        // Keep only positive-leading representatives, pairing each load once.
        for (Term& a : terms) {
            if (!a.load) continue;
            for (int k : a.coeff)
                if (k && !std::has_single_bit(u32(k < 0 ? -k : k))) return false;
            if (!a.coeff[0] && !a.coeff[1]) return false;
            for (Term& b : terms) {
                if (!b.load || b.minus || b.coeff[0] != -a.coeff[0] || b.coeff[1] != -a.coeff[1]) continue;
                a.minus = b.load;
                b.load = nullptr;
                if ((a.coeff[0] ? a.coeff[0] : a.coeff[1]) < 0) {
                    std::swap(a.load, a.minus);
                    for (int& k : a.coeff)
                        k = -k;
                }
                break;
            }
            if (!a.minus) return false;
        }
        for (int k = 0; k < 2; ++k) {
            bool positive = false;
            for (auto t : terms)
                positive |= t.load && t.coeff[k] > 0;
            if (!positive) return false;
        }
        return true;
    }

    // Window::match already bounds the sum of absolute weights by 128.
    // Reassociation and pairing can only decrease that bound.
    void emit(Function& f, const Window& w) {
        constexpr bool avx = target_has_x86_vector_ops;
        constexpr int halves = avx ? 1 : 2;
        const auto& c = w.c;
        Block* wide = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide);
        Inst* start = w.cursor->ops[c.pre_idx];
        Inst* out = plus(init, w.dst, bytes(init, start));
        Inst* safe = init.cmp(Op::Ule, start, init.constant(Ty::I32, -2 * w.count));
        for (auto row : w.rows) {
            Inst* p = init.offset(row.base, c.start->imm + row.lo);
            Inst* apart = separate(init, p, init.constant(Ty::I64, w.count + row.hi - row.lo), out,
                                   init.constant(Ty::I64, 8 * w.count));
            safe = init.make(Op::And, Ty::I32, {safe, apart});
        }
        Inst* after = init.make(Op::Add, Ty::I32, {start, init.constant(Ty::I32, 2 * w.count)});
        init.end(safe, wide, c.body);
        wide->preds = {c.pre};
        // On NEON, finish each eligible sum with a halfword MLA. Keep
        // a positive unit term to seed the sum before subtracting terms.
        // Share one multiplier across both outputs and all groups.
        usize deferred[2] = {terms.size(), terms.size()};
        Inst* two = nullptr;
        if constexpr (!avx) {
            for (int k = 0; k < 2; ++k) {
                bool unit = false;
                for (const Term& t : terms)
                    unit |= t.load && t.coeff[k] == 1;
                if (!unit) continue;
                for (usize t = 0; t < terms.size(); ++t)
                    if (terms[t].load && terms[t].coeff[k] == 2) deferred[k] = t;
            }
            if (deferred[0] < terms.size() || deferred[1] < terms.size()) {
                two = loop.make(Op::Splat, Ty::V128, {loop.constant(Ty::I32, 2)});
                two->mem = Ty::I16;
            }
        }
        // The last 16-byte group may repeat pixels already written. The
        // range tests above include the entire input halo and every store.
        for (i64 j = 0; j < w.count; j += 16) {
            i64 at = min(j, w.count - 16);
            auto load = [&](Inst* i) {
                auto [addr, off] = base_offset(i->ops[0]);
                Inst* p = loop.offset(addr->ops[0], c.start->imm + at + off);
                Inst* v = loop.load(Ty::V128, Ty::V128, p);
                v->set_align(1);
                return v;
            };
            auto op = [&](Op code, Inst* a, Inst* b) {
                Inst* v = loop.make(code, avx ? Ty::V256 : Ty::V128, {a, b});
                v->mem = Ty::I16;
                return v;
            };
            Inst* delta[halves][12]{};
            for (usize t = 0; t < terms.size(); ++t) {
                if (!terms[t].load) continue;
                Inst *x = load(terms[t].load), *y = load(terms[t].minus);
                for (int h = 0; h < halves; ++h) {
                    if constexpr (avx) {
                        Inst* a = ymm_op(loop, x86_vop_pmovx_ymm(false, 0), {x}, Ty::I16);
                        Inst* b = ymm_op(loop, x86_vop_pmovx_ymm(false, 0), {y}, Ty::I16);
                        delta[h][t] = op(Op::Sub, a, b);
                        continue;
                    }
                    i64 enc = h ? neon_vop_extend_high(true, 0) : x86_vop_pmovx_xmm(false, 0);
                    Inst* a = vec(loop, enc, {x}, Ty::I16);
                    Inst* b = vec(loop, enc, {y}, Ty::I16);
                    delta[h][t] = op(Op::Sub, a, b);
                }
            }
            for (int h = 0; h < halves; ++h) {
                Inst* sums[2]{};
                for (int k = 0; k < 2; ++k) {
                    for (int sign : {1, -1})
                        for (usize t = 0; t < terms.size(); ++t) {
                            int m = terms[t].coeff[k] * sign;
                            if (!delta[h][t] || m <= 0 || t == deferred[k]) continue;
                            Inst* v = delta[h][t];
                            if (m > 1) v = op(Op::Shl, v, loop.constant(Ty::I32, std::countr_zero(u32(m))));
                            sums[k] = sums[k] ? op(sign > 0 ? Op::Add : Op::Sub, sums[k], v) : v;
                        }
                    if (deferred[k] < terms.size())
                        sums[k] = vec(loop, neon_vop_mla(1), {sums[k], delta[h][deferred[k]], two}, Ty::I16);
                }
                if constexpr (avx) {
                    store_interleaved(loop, loop.offset(out, 8 * at), sums[0], sums[1]);
                    continue;
                }
                for (int k = 0; k < 2; ++k) {
                    Inst* z = vec(loop, neon_vop_permute(1, k ? 7 : 3), {sums[0], sums[1]}, Ty::I16);
                    for (int hi = 0; hi < 2; ++hi) {
                        i64 enc = hi ? neon_vop_extend_high(false, 1) : x86_vop_pmovx_xmm(true, 3);
                        Inst* v = vec(loop, enc, {z}, Ty::I32);
                        loop.store(Ty::V128, loop.offset(out, 8 * at + 64 * h + 32 * k + 16 * hi), v)->set_align(1);
                    }
                }
            }
        }
        loop.branch(nullptr, c.exit);
        Inst* inc = w.cursor->ops[c.back_idx];
        Inst* result = IRBuilder(f).after_phis(c.exit).make(Op::Phi, Ty::I32, {inc, after});
        for (Inst* i : insts_of(f))
            if (i != result && i->block != c.body)
                for (usize k = 0; k < i->ops.size(); ++k)
                    if (i->ops[k] == inc) set_operand(i, k, result);
        f.cfg_changed();
    }
};
} // namespace Ftl::Backend::ByteWindows
