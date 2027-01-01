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

    // Recognize a center row and neighbors at +/- the same unsigned
    // stride. One enclosing interval can cover all three input halos.
    static Inst* row_span(IRBuilder& ib, const Window& w, Inst* out) {
        if (w.rows.size() != 3) return nullptr;
        for (auto first : w.rows) {
            if (first.base->op != Op::Sub) continue;
            Inst *mid = first.base->ops[0], *stride = first.base->ops[1];
            if (stride->op != Op::ZExt || stride->ops[0]->ty != Ty::I32) continue;
            bool center = false, last = false;
            for (auto row : w.rows) {
                if (row.lo != first.lo || row.hi != first.hi) return nullptr;
                center |= row.base == mid;
                last |= row.base->op == Op::Add && row.base->ops[0] == mid && row.base->ops[1] == stride;
            }
            if (!center || !last) continue;
            Inst* p = ib.offset(first.base, w.c.start->imm + first.lo);

            // On the address ring the intervals overlap exactly for
            // -(output size - 1) <= out-p < size. Bias it to start at
            // zero, then remove the tag *after* subtraction on ARM64.
            // This also covers either range crossing the tag boundary.
            // Their combined length is below 2^34 bytes.
            i64 bias = 8 * w.count - 1;
            auto setup = invariant_setup(ib, w.c.pre, stride);
            Inst* limit = setup.offset(plus(setup, stride, stride), w.count + first.hi - first.lo + bias);
            Inst* delta = ib.make(Op::Sub, Ty::I64, {out, p});
            Inst* offset = ib.offset(delta, bias);
            if constexpr (!target_has_x86_vector_ops)
                offset = ib.make(Op::And, Ty::I64, {offset, ib.constant(Ty::I64, (i64{1} << 56) - 1)});
            return ib.cmp(Op::Uge, offset, limit);
        }
        return nullptr;
    }

    // When the inner preheader is itself a loop header, materialize
    // invariant terms once on the incoming edge of that loop.
    static IRBuilder invariant_setup(IRBuilder& init, Block* header, Inst* operand = nullptr) {
        if (header->preds.size() == 2)
            for (int i = 0; i < 2; ++i) {
                Block* p = header->preds[i];
                if (p != header && p->terminator()->op == Op::Br && dominates(p, header) &&
                    dominates(header, header->preds[1 - i]) && (!operand || dominates(operand->block, p)))
                    return init.before_terminator(p);
            }
        return init;
    }

    // Window::match already bounds the sum of absolute weights by 128.
    // Reassociation and pairing can only decrease that bound.
    bool can_widen(const Module& m, Function& f) const {
        for (auto& t : terms)
            if (t.load)
                for (int c : t.coeff)
                    if (c < -2 || c > 2) return false;
        return WordLoops::private_zmm_bank(m, f);
    }

    // Keep ZMM values private to a guarded memory operation. The rest of
    // this function, including any spills, can still execute on AVX2.
    void emit_wide(const Module& m, IRBuilder& loop, const Window& w, Inst* out) {
        u16 lanes[64];
        for (int k = 0; k < 32; ++k) {
            lanes[2 * k] = u16(k);
            lanes[2 * k + 1] = u16(k + 32);
        }
        Inst* indices = loop.make(Op::GlobalAddr, Ty::I64);
        set_imm(indices, pool_constant(m, loop.f, reinterpret_cast<const u8*>(lanes), sizeof(lanes)));
        for (i64 j = 0; j < w.count; j += 32) {
            i64 at = min(j, w.count - 32);
            Inst* op = loop.f.new_inst(Op::VMem, Ty::None);
            add_operand(op, loop.offset(out, 8 * at));
            add_operand(op, indices);
            op->imm = x86_vmem_diffs;
            int shift = 0;
            for (auto& t : terms) {
                if (!t.load) continue;
                for (Inst* i : {t.load, t.minus}) {
                    auto [addr, off] = base_offset(i->ops[0]);
                    add_operand(op, loop.offset(addr->ops[0], w.c.start->imm + at + off));
                }
                for (int coeff : t.coeff) {
                    op->imm |= i64(coeff + 2) << shift;
                    shift += 4;
                }
            }
            loop.put(op);
        }
    }

    void emit(Function& f, const Window& w, const Module* module = nullptr) {
        constexpr bool avx = target_has_x86_vector_ops;
        // Combine two groups only when this does not add another
        // 16 positions of work to the overlapping final group.
        const bool packed = avx && (w.count == 32 || w.count > 48);
        const int halves = avx && !packed ? 1 : 2;
        const int step = packed ? 32 : 16;
        const auto& c = w.c;
        Block* wide = f.new_block();
        c.pre->take_last();
        IRBuilder init(f, c.pre), loop(f, wide);
        Inst* start = w.cursor->ops[c.pre_idx];
        Inst* out = plus(init, w.dst, bytes(init, start));
        // The row is safe iff advancing the output index cannot wrap.
        // On Apple, let ADDS supply both the new cursor and the carry.
        Inst* after = nullptr;
        Inst* safe;
        if constexpr (target_os_macos && !avx) {
            after = init.make(Op::Add, Ty::I32, {start, init.constant(Ty::I32, 2 * w.count)});
            safe = init.cmp(Op::Uge, after, start);
        } else safe = init.cmp(Op::Ule, start, init.constant(Ty::I32, -2 * w.count));
        Inst* span = row_span(init, w, out);
        if (span) {
            safe = init.make(Op::And, Ty::I32, {safe, span});
        } else {
            for (auto row : w.rows) {
                Inst* p = init.offset(row.base, c.start->imm + row.lo);
                Inst* apart = separate(init, p, init.constant(Ty::I64, w.count + row.hi - row.lo), out,
                                       init.constant(Ty::I64, 8 * w.count));
                safe = init.make(Op::And, Ty::I32, {safe, apart});
            }
        }
        Inst* twice = nullptr;
        usize seed[2] = {terms.size(), terms.size()};
        bool doubled[2]{};
        for (usize t = 0; t < terms.size(); ++t) {
            if (!terms[t].load) continue;
            for (int k = 0; k < 2; ++k) {
                if (terms[t].coeff[k] == 1) seed[k] = t;
                doubled[k] |= terms[t].coeff[k] == 2;
            }
        }
        for (int k = 0; k < 2; ++k)
            if (!doubled[k]) seed[k] = terms.size();
        if (!avx && (doubled[0] || doubled[1])) {
            auto setup = invariant_setup(init, c.pre);
            twice = setup.make(Op::Splat, Ty::V128, {setup.constant(Ty::I32, 2)});
            twice->mem = Ty::I16;
        }
        Inst* coeffs[2]{};
        bool scaled[12]{};
        if (packed) {
            auto setup = invariant_setup(init, c.pre);
            // VPMADDUBSW with [1,-1] or [2,-2] forms one signed
            // difference per pair. Its magnitude is at most 510.
            for (usize t = 0; t < terms.size(); ++t) {
                if (!terms[t].load) continue;
                scaled[t] = ((terms[t].coeff[0] | terms[t].coeff[1]) & 1) == 0;
                Inst*& v = coeffs[scaled[t]];
                if (v) continue;
                i32 bits = scaled[t] ? i32(0xfe02fe02) : i32(0xff01ff01);
                v = setup.make(Op::Splat, Ty::V256, {setup.constant(Ty::I32, bits)});
                v->mem = Ty::I32;
            }
        }
        if (!after) after = init.make(Op::Add, Ty::I32, {start, init.constant(Ty::I32, 2 * w.count)});
        Block* join = c.exit;
        if (packed && module && can_widen(*module, f)) {
            Block *check = f.new_block(), *zmm = f.new_block();
            join = f.new_block();
            auto setup = invariant_setup(init, c.pre);
            Inst* addr = setup.make(Op::GlobalAddr, Ty::I64);
            set_imm(addr, module->avx_vnni_flag);
            Inst* flag = setup.load(Ty::I32, Ty::I32, addr);
            init.end(safe, check, c.body);
            check->preds = {c.pre};
            IRBuilder test(f, check), fast(f, zmm);
            Inst* enabled = test.make(Op::And, Ty::I32, {flag, test.constant(Ty::I32, 1)});
            test.branch(test.cmp(Op::Ne, enabled, test.constant(Ty::I32, 0)), zmm, wide);
            emit_wide(*module, fast, w, out);
            fast.branch(nullptr, join);
            IRBuilder(f, join).branch(nullptr, c.exit);
        } else {
            init.end(safe, wide, c.body);
            wide->preds = {c.pre};
        }
        // Cover long rows in adjacent pairs of 16-pixel windows. Move the
        // last pair back together so both halves can use paired loads.
        // Overlapping groups recompute the same pixels under the alias guard.
        const bool pair = target_os_macos && !avx && terms.size() <= 8 && w.count >= 32;
        Inst* pending[12][2]{};
        for (i64 j = 0; j < w.count; j += step) {
            bool first = pair && j % 32 == 0 && j + step < w.count;
            i64 at = min(j, w.count - (first ? 32 : step));
            auto load = [&](Inst* i, i64 delta) {
                auto [addr, off] = base_offset(i->ops[0]);
                Inst* p = loop.offset(addr->ops[0], c.start->imm + at + off + delta);
                Ty width = packed ? Ty::V256 : Ty::V128;
                Inst* v = loop.load(width, width, p);
                v->set_align(1);
                return v;
            };
            auto op = [&](Op code, Inst* a, Inst* b) {
                Inst* v = loop.make(code, avx ? Ty::V256 : Ty::V128, {a, b});
                v->mem = Ty::I16;
                return v;
            };
            Inst* delta[2][12]{};
            for (usize t = 0; t < terms.size(); ++t) {
                if (!terms[t].load) continue;
                auto read = [&](Inst* i, int side) {
                    Inst*& saved = pending[t][side];
                    Inst* v = saved ? saved : load(i, 0);
                    saved = first ? load(i, step) : nullptr;
                    return v;
                };
                Inst *x = read(terms[t].load, 0), *y = read(terms[t].minus, 1);
                for (int h = 0; h < halves; ++h) {
                    if constexpr (avx) {
                        if (packed) {
                            constexpr i64 flags = vop_l256 | vop_d256 | vop_x256 | vop_y256;
                            Inst* z = ymm_op(loop, flags | (h ? 0x68 : 0x60), {x, y}, Ty::I8);
                            delta[h][t] = ymm_op(loop, flags | (1 << vop_map_shift) | 4, {z, coeffs[scaled[t]]}, Ty::I16);
                            continue;
                        }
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
                    // With a positive unit term to seed the sum, finish
                    // subtractions before the doubled terms. This keeps
                    // the last packed products off the subtraction chain.
                    bool seeded = seed[k] < terms.size();
                    if (seeded) sums[k] = delta[h][seed[k]];
                    int first = seeded ? -1 : 1;
                    for (int sign : {first, -first})
                        for (usize t = 0; t < terms.size(); ++t) {
                            int m = terms[t].coeff[k] * sign / (scaled[t] ? 2 : 1);
                            if (!delta[h][t] || m <= 0 || (seeded && t == seed[k])) continue;
                            Inst* v = delta[h][t];
                            // MLA folds the shift and add into a single halfword operation.
                            if (twice && m == 2 && sign > 0 && sums[k]) {
                                sums[k] = vec(loop, neon_vop_mla(1), {sums[k], v, twice}, Ty::I16);
                                continue;
                            }
                            if (m > 1) v = op(Op::Shl, v, loop.constant(Ty::I32, std::countr_zero(u32(m))));
                            sums[k] = sums[k] ? op(sign > 0 ? Op::Add : Op::Sub, sums[k], v) : v;
                        }
                }
                if constexpr (avx) {
                    // Unpacking byte pairs leaves pixels 0..7 and 16..23
                    // in the first result and 8..15 and 24..31 in the next.
                    store_interleaved(loop, loop.offset(out, 8 * at + 64 * h), sums[0], sums[1], packed ? 128 : 64);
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
        loop.branch(nullptr, join);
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
