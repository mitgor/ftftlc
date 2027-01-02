// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/neon_vops.h"
#include "ir/x86_vops.h"
#include "ir/passes.h"

namespace Ftl::Backend::ScatterSLP {
using namespace IR;
using WordLoops::rhs;

// Prove non-aliasing for a pair of alternating planes. Keep a common
// row term symbolic: even at a wrapped edge the remaining byte offsets
// must differ by less than the plane stride. All arithmetic is modulo
// 2^64. Narrow operations are accepted only with an explicit range.
struct Span {
    i64 row = 0, lo = 0, hi = 0;
    bool small() const {
        constexpr i64 cap = 1LL << 30;
        return -cap <= row && row <= cap && -cap <= lo && hi <= cap && lo <= hi;
    }
};

struct Region {
    Block *head, *latch;
    Inst *iv, *row, *input, *output;
    i64 width, stride;
    Vec<Inst*> loads, stores;
    Vec<Pair<Inst*, Inst*>> reloads;
    int fuel = 1024;

    bool span(Inst* v, Span& s) {
        if (--fuel < 0 || v->ty != Ty::I64) return false;
        if (v == row)
            s = {1, 0, 0};
        else if (v == iv)
            s = {0, 0, width - 1};
        else if (v->is_const())
            s = {0, v->imm, v->imm};
        else if (v->op == Op::ZExt && v->ops[0]->op == Op::And && v->ops[0]->ty == Ty::I32 &&
                 v->ops[0]->ops[1]->is_const() && v->ops[0]->ops[1]->imm >= 0)
            s = {0, 0, v->ops[0]->ops[1]->imm};
        else if (v->op == Op::Add || (v->op == Op::Phi && v->ops.size() == 2 && v->block != head)) {
            Span a, b;
            if (!span(v->ops[0], a) || !span(v->ops[1], b)) return false;
            if (v->op == Op::Add)
                s = {a.row + b.row, a.lo + b.lo, a.hi + b.hi};
            else {
                if (a.row != b.row) return false;
                s = {a.row, min(a.lo, b.lo), max(a.hi, b.hi)};
            }
        } else if ((v->op == Op::Mul || v->op == Op::Shl) && v->ops[1]->is_const()) {
            i64 scale = v->ops[1]->imm;
            if (scale < 0 || scale > (v->op == Op::Shl ? 16 : 65536) || !span(v->ops[0], s)) return false;
            if (v->op == Op::Shl) scale = 1LL << scale;
            s = {scale * s.row, scale * s.lo, scale * s.hi};
        } else
            return false;
        return s.small();
    }

    bool planes() {
        Inst* addr = loads.front()->ops[0];
        if (addr->op != Op::Add || addr->ty != Ty::I64) return false;
        input = addr->ops[0];
        Inst* first = stores.front()->ops[0];
        if (first->op != Op::Add || first->ty != Ty::I64) return false;
        output = first->ops[0];
        if (input->op != Op::Add || output->op != Op::Add || input->ops[0] != output->ops[0]) return false;
        Inst *a = input->ops[1], *b = output->ops[1];
        if (a->op != Op::Mul || !a->ops[1]->is_const() || !rhs(b, Op::Mul, a->ops[1]->imm)) return false;
        stride = a->ops[1]->imm;
        if (stride <= 0 || stride > (1LL << 32) || a->ops[0]->op != Op::ZExt || b->ops[0]->op != Op::ZExt) return false;
        Inst *bit = a->ops[0]->ops[0], *flip = b->ops[0]->ops[0];
        if (!rhs(bit, Op::And, 1) || !rhs(flip, Op::Xor, 1) || flip->ops[0] != bit) return false;
        Inst* scale = addr->ops[1];
        if (!rhs(scale, Op::Shl, 2) || scale->ops[0]->op != Op::Mul) return false;
        Inst* cell = scale->ops[0]->ops[0];
        if (cell->op != Op::Add || cell->ops[1] != iv) return false;
        row = cell->ops[0];
        Span src;
        if (!span(scale, src)) return false;
        for (usize k = 1; k < loads.size(); ++k) {
            Inst* p = loads[k]->ops[0];
            if (!rhs(p, Op::Add, 4 * k) || p->ops[0] != addr) return false;
        }
        src.hi += 4 * (i64(loads.size()) - 1);
        for (Inst* st : stores) {
            Inst* p = st->ops[0];
            Span dst;
            fuel = 128;
            if (p->op != Op::Add || p->ops[0] != output || !span(p->ops[1], dst) || dst.row != src.row ||
                dst.hi - src.lo + 4 > stride || src.hi - dst.lo + 4 > stride)
                return false;
        }
        return true;
    }

    // Follow straight-line code interspersed with address diamonds.
    // Every store is unconditional and the only loads after the first
    // store must read previously loaded words from the opposite plane.
    bool match(Block* h) {
        if (h->preds.size() != 2 || h->count_leading(Op::Phi) != 1 || h->insts.size() < 32) return false;
        head = h;
        iv = h->insts.front();
        if (iv->ty != Ty::I64 || !iv->ops[0]->is_const(0) || !rhs(iv->ops[1], Op::Add, 1) || iv->ops[1]->ops[0] != iv)
            return false;
        latch = h->preds[1];
        Inst* end = latch->terminator();
        if (latch == head || end->op != Op::CondBr || latch->succs[0] != head || latch->succs[1] == head) return false;
        Inst* test = end->ops[0];
        if (test->op != Op::Slt || test->ops[0] != iv->ops[1] || !test->ops[1]->is_const()) return false;
        width = test->ops[1]->imm;
        if (width < 1 || width > 65536) return false;
        Block* b = head;
        for (int step = 0; step < 24; ++step) {
            for (Inst* i : b->insts) {
                if (i->op == Op::Store) {
                    if (i->mem != Ty::F32 || i->ops[1]->ty != Ty::F32 || stores.size() >= 9) return false;
                    stores.push_back(i);
                } else if (i->op == Op::Load) {
                    if (i->mem != Ty::F32 || i->ty != Ty::F32) return false;
                    if (stores.empty()) {
                        if (b != head || loads.size() >= 32) return false;
                        loads.push_back(i);
                    } else {
                        Inst* found = nullptr;
                        for (Inst* l : loads)
                            if (l->ops[0] == i->ops[0]) found = l;
                        if (!found) return false;
                        reloads.push_back({i, found});
                    }
                } else if (i->op != Op::Phi && i != b->terminator() && !is_pure(i->op))
                    return false;
            }
            if (b == latch) return stores.size() >= 8 && loads.size() >= 8 && planes();
            if (stores.empty() || b->terminator()->op != Op::CondBr) return false;
            Block *x = b->succs[0], *y = b->succs[1];
            if (x == y) return false;
            for (Block* arm : {x, y}) {
                if (arm->preds.size() != 1 || arm->terminator()->op != Op::Br) return false;
                for (Inst* i : arm->insts)
                    if (i != arm->terminator() && !is_pure(i->op)) return false;
            }
            b = x->succs[0];
            if (y->succs[0] != b || b->preds.size() != 2 || b == head) return false;
        }
        return false;
    }
};

struct Pack {
    Inst* v[4];
    Inst* result = nullptr;
};

struct Builder {
    const Module& module;
    Region& region;
    IRBuilder ib;
    Vec<Pack> cache;
    Vec<Pair<Inst*, Inst*>> scalars;
    int budget = 256;
    int packed = 0;

    Inst* scalar(Inst* i) {
        if (--budget < 0 || i->ty != Ty::F32) return nullptr;
        for (auto [x, y] : region.reloads)
            if (x == i) return y;
        for (auto [x, y] : scalars)
            if (x == i) return y;
        if (i->block == region.head && region.head->index_of(i) < region.head->index_of(region.stores[0])) return i;
        if (i->op != Op::FConst && i->op != Op::FMul && i->op != Op::FAdd && i->op != Op::FSub && i->op != Op::FNeg)
            return nullptr;
        Inst* copy = clone_inst(ib.f, i);
        for (Inst* o : i->ops) {
            Inst* a = scalar(o);
            if (!a) return nullptr;
            copy->ops.push_back(a);
        }
        ib.put(copy);
        scalars.push_back({i, copy});
        return copy;
    }

    Inst* broadcast(Inst* x) {
        Inst* v = ib.make(Op::Splat, Ty::V128, {x});
        v->mem = Ty::F32;
        return v;
    }

    // A mix of x, -x and constant multiples of x is one vector multiply
    // by a scalar lane. Keep zero coefficients as real multiplications.
    Inst* scale(Inst* x, Pack& p) {
        if (x->op != Op::FDiv) return nullptr;
        u32 bits[4], signs[4] = {};
        bool negate = false, any_mul = false;
        for (int k = 0; k < 4; ++k) {
            Inst* v = p.v[k];
            if (v == x) bits[k] = 0x3f800000;
            else if (v->op == Op::FNeg && v->ops[0] == x) {
                bits[k] = 0x3f800000;
                signs[k] = 0x80000000;
                negate = true;
            }
            else if (v->op == Op::FMul && v->ops[0] == x && v->ops[1]->op == Op::FConst) {
                bits[k] = std::bit_cast<u32>(f32_value(v->ops[1]->fimm));
                any_mul = true;
            } else return nullptr;
        }
        if (!any_mul) return nullptr;
        Inst* lane = scalar(x);
        if (!lane) return nullptr;
        Inst* factors = ib.make(Op::VConst, Ty::V128);
        factors->imm = pool_constant(module, ib.f, reinterpret_cast<const u8*>(bits), sizeof(bits));
        Inst* product = ib.make(Op::FMul, Ty::V128, {broadcast(lane), factors});
        product->mem = Ty::F32;
        if (!negate) return product;
        // FNEG flips even the sign of a NaN. Multiplying by -1 need not.
        Inst* sign = ib.make(Op::VConst, Ty::V128);
        sign->imm = pool_constant(module, ib.f, reinterpret_cast<const u8*>(signs), sizeof(signs));
        Inst* result = ib.make(Op::Xor, Ty::V128, {product, sign});
        result->mem = Ty::I8;
        return result;
    }

    Inst* vector(Pack p) {
        if (--budget < 0) return nullptr;
        for (Inst*& i : p.v) {
            if (i->ty != Ty::F32) return nullptr;
            for (auto [x, y] : region.reloads)
                if (x == i) i = y;
        }
        for (const Pack& old : cache)
            if (std::equal(old.v, old.v + 4, p.v)) return old.result;
        Inst* x = p.v[0];
        bool same = true, constants = true, arithmetic = x->op == Op::FAdd || x->op == Op::FSub || x->op == Op::FMul;
        for (Inst* i : p.v) {
            same &= i == x;
            constants &= i->op == Op::FConst;
            arithmetic &= i->op == x->op;
        }
        if (same) {
            Inst* a = scalar(x);
            if (!a) return nullptr;
            p.result = broadcast(a);
        } else if (constants) {
            u32 bits[4];
            for (int k = 0; k < 4; ++k) bits[k] = std::bit_cast<u32>(f32_value(p.v[k]->fimm));
            p.result = ib.make(Op::VConst, Ty::V128);
            p.result->imm = pool_constant(module, ib.f, reinterpret_cast<const u8*>(bits), sizeof(bits));
        } else if (arithmetic) {
            Pack a{}, b{};
            for (int k = 0; k < 4; ++k) a.v[k] = p.v[k]->ops[0], b.v[k] = p.v[k]->ops[1];
            Inst *left = vector(a), *right = vector(b);
            if (!left || !right) return nullptr;
            p.result = ib.make(x->op, Ty::V128, {left, right});
            p.result->mem = Ty::F32;
            ++packed;
        } else {
            for (usize i = 0; i + 4 <= region.loads.size(); ++i)
                if (std::equal(p.v, p.v + 4, region.loads.begin() + i)) {
                    p.result = ib.load(Ty::V128, Ty::V128, x->ops[0]);
                    p.result->set_align(1);
                    break;
                }
            if (!p.result) {
                // Broadcast the most common lane, then insert only exceptions.
                for (Inst* i : p.v)
                    if (std::count(p.v, p.v + 4, i) > std::count(p.v, p.v + 4, x)) x = i;
                if constexpr (target_os_macos || target_is_x64) {
                    if (Inst* product = scale(x, p)) {
                        p.result = product;
                        cache.push_back(p);
                        return product;
                    }
                }
                Inst* common = scalar(x);
                if (!common) return nullptr;
                p.result = broadcast(common);
                for (int k = 0; k < 4; ++k) {
                    if (p.v[k] == x) continue;
                    Inst* elt = scalar(p.v[k]);
                    if (!elt) return nullptr;
                    Inst* v = broadcast(elt);
                    p.result = ib.make(Op::VOp, Ty::V128, {p.result, v});
                    if constexpr (target_is_x64)
                        p.result->imm = 0x0c | (2 << vop_map_shift) | vop_has_imm | (i64(1) << (k + vop_imm_shift));
                    else
                        p.result->imm = 0x0e | (2 << vop_map_shift) | vop_has_imm | (i64(3) << (2 * k + vop_imm_shift));
                }
            }
        }
        cache.push_back(p);
        return p.result;
    }
};

#ifdef FTL_ARCH_A64
// Group independent cells across columns. Keep one cell per lane and
// replay the scalar scatter addresses in their original program order.
struct Cells {
    Region& r;
    IRBuilder ib;
    ValueMap values{};
    int fuel = 320;

    Inst* zip(Inst* x, Inst* y, bool high, int size) {
        Inst* v = ib.make(Op::VOp, Ty::V128, {x, y});
        v->imm = neon_vop_misc(false, size, high ? 23 : 19);
        return v;
    }

    Inst* splat(Inst* x) {
        Inst* v = ib.make(Op::Splat, Ty::V128, {x});
        v->mem = Ty::F32;
        return v;
    }

    // Transpose four adjacent fields at a time with 32-bit and 64-bit
    // ZIPs. A partial tile reads only the original scalar addresses.
    void gather(Inst* base, i64 stride) {
        usize k = 0;
        for (; k + 4 <= r.loads.size(); k += 4) {
            Inst* a[4];
            for (int j = 0; j < 4; ++j) {
                a[j] = ib.load(Ty::V128, Ty::V128, ib.offset(base, 4 * i64(k) + stride * j));
                a[j]->set_align(1);
            }
            for (int j = 0; j < 2; ++j) {
                Inst *x = zip(a[0], a[1], j, 2), *y = zip(a[2], a[3], j, 2);
                for (int n = 0; n < 2; ++n)
                    values.set(r.loads[k + 2 * j + n], zip(x, y, n, 3));
            }
        }
        for (; k < r.loads.size(); ++k) {
            Inst* a[4];
            for (int j = 0; j < 4; ++j) {
                Inst* x = ib.load(Ty::F32, Ty::F32, ib.offset(base, 4 * i64(k) + stride * j));
                x->set_align(1);
                a[j] = splat(x);
                a[j]->imm = splat_low_any;
            }
            values.set(r.loads[k], zip(zip(a[0], a[1], false, 2), zip(a[2], a[3], false, 2), false, 3));
        }
    }

    Inst* vector(Inst* x) {
        if (--fuel < 0 || x->ty != Ty::F32) return nullptr;
        for (auto [old, load] : r.reloads)
            if (x == old) x = load;
        if (Inst* v = values.find(x)) return v;
        Inst* v;
        if (x->op == Op::FConst) {
            v = splat(x);
        } else if (x->op == Op::FNeg) {
            Inst* a = vector(x->ops[0]);
            if (!a) return nullptr;
            Inst* sign = ib.make(Op::FConst, Ty::F32);
            sign->fimm = -0.0;
            v = ib.make(Op::Xor, Ty::V128, {a, splat(sign)});
            v->mem = Ty::I8;
        } else {
            if (x->op != Op::FAdd && x->op != Op::FSub && x->op != Op::FMul && x->op != Op::FDiv)
                return nullptr;
            Inst *a = vector(x->ops[0]), *b = vector(x->ops[1]);
            if (!a || !b) return nullptr;
            v = ib.make(x->op, Ty::V128, {a, b});
            v->mem = Ty::F32;
        }
        values.set(x, v);
        return v;
    }
};

inline bool group_cells(Function& f, Region& r) {
    Block* h = r.head;
    if (h->in_handler || h->preds.size() != 2 || h->preds[1] != h ||
        h->succs.size() != 2 || h->succs[0] != h || h->count_leading(Op::Phi) != 1 ||
        h->insts.front() != r.iv || h->terminator()->op != Op::CondBr) return false;
    Inst* cmp = h->terminator()->ops[0];
    if (!rhs(cmp, Op::Slt, r.width) || cmp->ops[0] != r.iv->ops[1]) return false;
    for (Block* b : f.blocks)
        if (b != h)
            for (Inst* v : b->insts)
                for (Inst* op : v->ops)
                    if (op->block == h) return false;
    for (Inst* v : r.stores)
        if (!contains(h->insts, v)) return false;
    for (Inst* v : r.loads)
        if (!contains(h->insts, v)) return false;
    // The address of lane j must be the first address plus j strides.
    // Region::planes excludes overlap with every destination in the row.
    Inst* base = r.loads.front()->ops[0];
    if (base->op != Op::Add || !rhs(base->ops[1], Op::Shl, 2)) return false;
    Inst* scale = base->ops[1]->ops[0];
    if (scale->op != Op::Mul || !scale->ops[1]->is_const() || scale->ops[1]->imm < 1 ||
        scale->ops[1]->imm > 65536 || scale->ops[0]->op != Op::Add ||
        scale->ops[0]->ops[1] != r.iv || scale->ops[0]->ops[0]->block == h || base->ops[0]->block == h)
        return false;
    Vec<Inst*> seq;
    Cells c{r, IRBuilder(f).collect(h, seq)};
    c.gather(base, scale->ops[1]->imm * 4);
    Vec<Inst*> out;
    for (Inst* st : r.stores) {
        Inst* vec = c.vector(st->ops[1]);
        if (!vec) return false;
        out.push_back(vec);
    }
    // Duplicate only pure integer address expressions. Scatter one
    // complete cell before the next, even when destinations coincide.
    auto& ib = c.ib;
    for (int j = 0; j < 4; ++j) {
        ValueMap map;
        map.set(r.iv, ib.offset(r.iv, j));
        int budget = 512;
        auto address = [&](auto& self, Inst* x) -> Inst* {
            if (--budget < 0) return nullptr;
            if (x->block != h || x->is_const()) return x;
            if (Inst* found = map.find(x)) return found;
            if (!is_pure(x->op) || x->op == Op::Phi || !is_int_ty(x->ty)) return nullptr;
            Inst* y = clone_inst(f, x);
            for (Inst* v : x->ops) {
                Inst* z = self(self, v);
                if (!z) return nullptr;
                y->ops.push_back(z);
            }
            map.set(x, y);
            return ib.put(y);
        };
        for (usize k = 0; k < out.size(); ++k) {
            Inst* dest = address(address, r.stores[k]->ops[0]);
            if (!dest) return false;
            Inst* v = out[k];
            if (j) {
                v = ib.make(Op::VOp, Ty::V128, {v});
                v->imm = neon_vop_dup_lane(2, j);
            }
            Inst* lane = ib.make(Op::VToInt, Ty::F32, {v});
            lane->imm = i64(VToIntKind::LowF32);
            ib.store(Ty::F32, dest, lane)->set_align(1);
        }
    }

    Inst* next = ib.offset(r.iv, 4);
    set_operand(r.iv, 1, next);
    set_operand(h->terminator(), 0, ib.make(Op::Slt, Ty::I32, {next, cmp->ops[1]}));
    for (Inst* st : r.stores) h->erase_inst(st);
    h->insert_range(h->insts.size() - 1, seq.begin(), seq.end());
    eliminate_dead_code(f);
    return true;
}
#endif

// A row's boundary tests are invariant across its cells. When all are
// false, a second copy of the loop can skip the per-store selections.
// Keep the original loop for the rows that need boundary handling.
inline void interior_rows(const Module& m, Function& f, Block* h, bool grouped = false) {
    Block *pre = h->preds[0], *exit = h->succs[1];
    if (h->in_handler || exit->count_leading(Op::Phi)) return;
    for (Block* b : f.blocks)
        if (b != h)
            for (Inst* v : b->insts)
                for (Inst* op : v->ops)
                    if (op->block == h) return;
    Vec<Inst*> choices, flags;
    for (Inst* v : h->insts) {
        if (v->op != Op::Select || v->ty != Ty::I64) continue;
        Inst* cond = v->ops[0];
        if (cond->ty != Ty::I32 || cond->block == h || !is_int_compare(cond->op)) continue;
        choices.push_back(v);
        if (!contains(flags, cond)) flags.push_back(cond);
    }
    if (choices.size() < 4 || flags.size() > 8) return;
    Vec<Block*> map(f.blocks.size(), nullptr);
    ValueMap vm(usize(f.next_id));
    clone_region(f, {h}, map, vm);
    Block* hot = map[h->id];
    pre->take_last();
    IRBuilder route(f, pre);
    Inst* any = flags.front();
    for (usize j = 1; j < flags.size(); ++j) any = route.make(Op::Or, Ty::I32, {any, flags[j]});
    route.end(any, h, hot);
    exit->preds.push_back(hot);
    Replacer repl(f);
    for (Inst* v : choices) repl.set(vm.get(v), vm.get(v->ops[2]));
    repl.apply(f);

    // Split (row + column) * stride into a loop invariant and a
    // column term shared by neighboring stores, modulo 2^64.
    Vec<Inst*> products;
    for (Inst* v : hot->insts)
        if (v->op == Op::Mul && v->ty == Ty::I64 && v->ops[1]->is_const() &&
            v->ops[0]->op == Op::Add && v->ops[0]->ops[0]->block != hot)
            products.push_back(v);
    Replacer split(f);
    for (Inst* v : products) {
        auto ir = IRBuilder(f).before(v);
        Inst* row = ir.make(Op::Mul, Ty::I64, {v->ops[0]->ops[0], v->ops[1]});
        Inst* col = ir.make(Op::Mul, Ty::I64, {v->ops[0]->ops[1], v->ops[1]});
        split.set(v, ir.make(Op::Add, Ty::I64, {row, col}));
    }
    split.apply(f);
    f.cfg_changed();
    compute_rpo(f);
    compute_dominators(f);
    eliminate_dead_code(f);
    local_value_numbering(m, f);
    hoist_loop_invariants(m, f);
    eliminate_dead_code(f);

    // For short, fixed rows, expose the column offsets as constants.
    // Bound replication and leave the larger boundary path rolled.
    if (!grouped || hot->count_leading(Op::Phi) != 1 || hot->preds.size() != 2 || hot->preds[1] != hot ||
        hot->succs.size() != 2 || hot->succs[0] != hot || hot->succs[1] != exit ||
        hot->terminator()->op != Op::CondBr) return;
    Inst* iv = hot->insts.front();
    Inst* test = hot->terminator()->ops[0];
    if (iv->ty != Ty::I64 || !iv->ops[0]->is_const(0) || !rhs(iv->ops[1], Op::Add, 4) ||
        iv->ops[1]->ops[0] != iv || test->op != Op::Slt || test->ops[0] != iv->ops[1] ||
        !test->ops[1]->is_const()) return;
    i64 width = test->ops[1]->imm;
    if (width < 8 || width > 16 || width % 4 || hot->insts.size() * (width / 4) > 3500) return;
    hot->take_last();
    usize end = hot->insts.size();
    ValueMap values;
    for (i64 col = 4; col < width; col += 4) {
        values.set(iv, IRBuilder(f, hot).constant(Ty::I64, col));
        for (usize k = 1; k < end; ++k)
            clone_mapped(f, hot->insts[k], hot, values);
    }
    remove_pred(hot, hot);
    hot->succs = {exit};
    IRBuilder(f, hot).make(Op::Br, Ty::None);
    f.cfg_changed();
    compute_rpo(f);
    compute_dominators(f);
    simplify(f);
    eliminate_dead_code(f);
    local_value_numbering(m, f);
    hoist_loop_invariants(m, f);
    eliminate_dead_code(f);
}

#ifdef FTL_ARCH_A64
// Start the next cell's reduction and divides before scattering this
// cell's results. Region::planes proved the input words are invariant
// across every store in the row, including wrapped neighbors.
inline void pipeline_cells(const Module& m, Function& f, const Region& r) {
    Block* h = r.head;
    if (rounding_math || r.width < 8 || !std::has_single_bit(u64(r.width)) ||
        h->preds.size() != 2 || h->preds[1] != h || h->preds[0]->succs.size() != 1 ||
        h->succs.size() != 2 || h->succs[0] != h || h->count_leading(Op::Phi) != 1 ||
        h->insts.front() != r.iv || !r.iv->ops[0]->is_const(0) ||
        !rhs(r.iv->ops[1], Op::Add, 1) || r.iv->ops[1]->ops[0] != r.iv)
        return;
    Inst* cmp = h->terminator()->ops[0];
    if (!rhs(cmp, Op::Slt, r.width) || cmp->ops[0] != r.iv->ops[1]) return;
    // Only pipeline a straight-line prefix of original plane loads and
    // plain arithmetic, ending at the last scalar divide before a store.
    usize end = 0, store = 0;
    for (usize k = 1; k < h->insts.size(); ++k) {
        Inst* v = h->insts[k];
        if (v->op == Op::Store) {
            store = k;
            break;
        }
        if (v->op == Op::FDiv && v->ty == Ty::F32) end = k;
    }
    if (!end || end > 64 || !store) return;
    Vec<Inst*> prefix;
    for (usize k = 1; k <= end; ++k) {
        Inst* v = h->insts[k];
        if (v->op == Op::Load) {
            if (!contains(r.loads, v)) return;
        } else if (v->op != Op::Add && v->op != Op::Mul && v->op != Op::Shl && v->op != Op::Trunc &&
                   v->op != Op::FAdd && v->op != Op::FSub && v->op != Op::FDiv)
            return;
        prefix.push_back(v);
    }
    for (Block* b : f.blocks)
        if (b != h)
            for (Inst* v : b->insts)
                for (Inst* op : v->ops)
                    if (op->block == h && contains(prefix, op)) return;

    // Seed with column zero. On the final iteration wrap to that same
    // valid cell instead of speculatively loading beyond the row.
    ValueMap initial, ahead, carry;
    auto setup = IRBuilder(f).before_terminator(h->preds[0]);
    Vec<Inst*> seq;
    auto next = IRBuilder(f).collect(h, seq);
    initial.set(r.iv, r.iv->ops[0]);
    Inst* col = next.make(Op::Add, Ty::I64, {r.iv, next.constant(Ty::I64, 1)});
    ahead.set(r.iv, next.make(Op::And, Ty::I64, {col, next.constant(Ty::I64, r.width - 1)}));
    auto phis = IRBuilder(f).after_phis(h);
    for (Inst* v : prefix) {
        auto copy = [&](IRBuilder& ir, ValueMap& map) {
            Inst* c = clone_inst(f, v);
            for (Inst* op : v->ops) c->ops.push_back(map.get(op));
            map.set(v, c);
            return ir.put(c);
        };
        Inst *a = copy(setup, initial), *b = copy(next, ahead);
        carry.set(v, phis.make(Op::Phi, v->ty, {a, b}));
    }
    // Leave the final vector operations independent of the next cell's
    // divide. Avoid extending the live ranges across the entire cell.
    usize at = store > end + 6 ? store - 6 : end + 1;
    h->insert_range(at + prefix.size(), seq.begin(), seq.end());
    for (usize k = h->index_of(prefix.back()) + 1; k < h->insts.size(); ++k) {
        Inst* v = h->insts[k];
        for (usize j = 0; j < v->ops.size(); ++j)
            if (Inst* incoming = carry.find(v->ops[j])) set_operand(v, j, incoming);
    }
    eliminate_dead_code(f);
    interior_rows(m, f, h);
}
#endif

inline void lower(const Module& m, Function& f) {
    for (Block* h : f.blocks) {
        Region r{};
        if (!r.match(h)) continue;
        // Collect speculatively so a failed match leaves the scalar graph intact.
        Vec<Inst*> seq;
        Builder gen{m, r, IRBuilder(f).collect(h, seq)};
        // The last four pairs may follow a single independent scalar store.
        usize first = r.stores.size() - 8;
        Inst* vectors[2];
        for (int j = 0; j < 2; ++j) {
            Pack p{};
            for (int k = 0; k < 4; ++k) p.v[k] = r.stores[first + 2 * k + j]->ops[1];
            vectors[j] = gen.vector(p);
        }
        if (!vectors[0] || !vectors[1] || gen.packed < 10) continue;
        // Try the cell-wise layout only after the pair matcher has
        // established that there is enough packed work to amortize it.
        bool across = target_os_macos && !rounding_math && r.width % 4 == 0 && r.loads.size() <= 12;
        if (!across) {
            // Keep both four-lane results independent. Joining just the shared
            // subtraction on x64 costs a duplicate load, insert and extract.
            // Materializing a nonuniform vector literal can take several MOVK
            // instructions. Keep it outside the inner loop.
            usize used = 0;
            for (Inst* i : seq) {
                if (i->op == Op::VConst)
                    h->preds[0]->insert_before_terminator(i);
                else
                    seq[used++] = i;
            }
            h->insert_range(h->index_of(r.stores[0]), seq.begin(), seq.begin() + used);
            for (int j = 0; j < 8; ++j) {
                Inst* store = r.stores[first + j];
                auto ib = IRBuilder(f).before(store);
                Inst* v = vectors[j % 2];
                if (j >= 2) {
                    v = ib.make(Op::VOp, Ty::V128, {v});
                    if constexpr (target_is_x64)
                        v->imm = 0x70 | vop_unary | vop_has_imm | (i64(0x55 * (j / 2)) << vop_imm_shift);
                    else
                        v->imm = neon_vop_dup_lane(2, j / 2);
                }
                Inst* lane = ib.make(Op::VToInt, Ty::F32, {v});
                lane->imm = i64(VToIntKind::LowF32);
                set_operand(store, 1, lane);
            }
            eliminate_dead_code(f);
        }
        if (a64_cortex_a76 || target_os_macos || target_is_x64) {
            // The address diamonds contain only pure operations. Give
            // if-conversion room to share the wrapped index arithmetic.
            for (Block* b = h; b != r.latch; b = b->succs[0]->succs[0])
                b->terminator()->unpredictable = true;
            if_convert(f, true);
            simplify_cfg(f);
            bool grouped = false;
#ifdef FTL_ARCH_A64
            // A failed grouping keeps the if-converted scalar loop intact.
            if (across && contains(f.blocks, h)) grouped = group_cells(f, r);
#endif
            simplify(f);
            local_value_numbering(m, f);
            hoist_loop_invariants(m, f);
            eliminate_dead_code(f);
            if (contains(f.blocks, h)) {
                if constexpr (target_os_macos || target_is_x64) {
                    // Let the hardware overlap successive iterations. Carrying
                    // the next cell's reduction in phis increases register pressure.
                    if (h->preds.size() == 2 && h->preds[1] == h && h->preds[0]->succs.size() == 1 &&
                        h->succs.size() == 2 && h->succs[0] == h && h->succs[1] != h)
                        interior_rows(m, f, h, grouped);
                }
#ifdef FTL_ARCH_A64
                else pipeline_cells(m, f, r);
#endif
            }
        }
        if (verify_enabled()) verify_dominance(f, "scatter SLP");
        return;
    }
}
} // namespace Ftl::Backend::ScatterSLP
