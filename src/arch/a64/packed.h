// MIT License, see LICENSE
#pragma once
#include "arch/a64/field_tails.h"
#include "arch/ia32/byte_or.h"
#include "arch/ia32/ranges.h"
#include "arch/ia32/shifts.h"
#include "arch/mcu/append.h"
#include "arch/mcu/xtensa.h"

namespace Ftl::Backend::Packed64 {
using namespace IR;

// Search e=2,3,... for x>>e < 2^p. Clamp bit_length(x)-p to
// at least two by setting bit p+1. CLZ now has a nonzero operand.
inline void shifts(Function& f) {
    bool changed = false;
    for (Block* b : f.blocks) {
        unsigned skip;
        Inst* x = IA32::shift_search(f, b, skip);
        if (!x) continue;
        Inst* inc = b->insts[0]->ops[1];
        auto ib = IRBuilder(f).before(inc);
        Inst* v = ib.make(Op::Or, Ty::I32, {x, ib.constant(Ty::I32, 1u << skip)});
        Inst* zeros = ib.make(Op::Clz, Ty::I32, {v});
        set_form(inc, Op::Sub, {ib.constant(Ty::I32, 33 - skip), zeros});
        inc->drop_ub_flags();
        set_operand(b->terminator(), 0, ib.constant(Ty::I32, 0));
        changed = true;
    }
    if (changed) {
        fold_constant_branches(f);
        eliminate_dead_code(f);
    }
}

// Factor a lookup when all entries equal the prefix value plus a
// bit-reversed suffix. MCU::factor_pairs checks every original row.
inline void compact(Function& f, Vec<u16>& table) {
    Vec<u16> rows = table;
    unsigned bits = MCU::factor_pairs(rows);
    if (!bits) return;
    // The width can be extracted from the base independently of the
    // suffix. Prove this and that the shift is in range for every row.
    for (usize j = 0; j < table.size(); ++j) {
        unsigned w = table[j] >> 12;
        if (w <= bits || w != unsigned(rows[j & (rows.size() - 1)] >> 12)) return;
    }
    table = std::move(rows);
    for (Inst* i : insts_of(f)) {
        if (i->op != Op::GOp || i->imm != i64(GOpKind::SelectTable)) continue;
        auto ib = IRBuilder(f).before(i);
        auto c = [&](u32 k) { return ib.constant(Ty::I32, k); };
        Inst* key = i->ops[0];
        Inst* idx = ib.make(Op::And, Ty::I32, {key, c((1u << bits) - 1)});
        Inst* base = ib.make(Op::GOp, Ty::I32, {idx});
        base->imm = i64(GOpKind::SelectTable);
        Inst* tail = ib.make(Op::Shr, Ty::I32, {key, c(bits)});
        Inst* rev = ib.make(Op::GOp, Ty::I32, {tail});
        rev->imm = i64(GOpKind::BitReverse);
        Inst* width = ib.make(Op::Shr, Ty::I32, {base, c(12)});
        Inst* sh = ib.make(Op::Sub, Ty::I32, {c(32 + bits), width});
        Inst* delta = ib.make(Op::Shr, Ty::I32, {rev, sh});
        for (Inst* u : insts_of(f))
            if (BitWindow::right(u, Op::Shr, 12) && u->ops[0] == i) set_operand(u, 0, base);
        set_form(i, Op::Add, {base, delta});
        i->drop_ub_flags();
        return;
    }
}

// Take eight iterations at once only if the source is entirely
// behind the store and neither byte index can wrap. Keep a scalar
// tail, including the original loop's last iteration and live-outs.
inline void copy_chunks(Function& f, const MCU::ForwardCopy& s) {
    if (!s.pre) return;
    Block* head = s.pre->succs[0];
    Inst *cursor = head->insts[0], *count = head->insts[1];
    Block* wide = f.new_block();
    s.pre->take_last();
    IRBuilder ib(f, s.pre);
    auto c = [&](i64 v) { return ib.constant(Ty::I32, v); };
    Inst* d = s.distance;
    Inst* mask = ib.make(Op::Or, Ty::I32, {s.index, s.count});
    Inst* bounded = ib.cmp(Op::Ult, mask, c(1 << 28));
    Inst* far = ib.cmp(Op::Uge, d, c(8));
    Inst* valid = ib.cmp(Op::Ule, d, s.index);
    Inst* long_run = ib.cmp(Op::Ugt, s.count, c(8));
    Inst* size = ib.make(Op::And, Ty::I32, {bounded, long_run});
    Inst* behind = ib.make(Op::And, Ty::I32, {far, valid});
    ib.end(ib.make(Op::And, Ty::I32, {size, behind}), wide, head);
    wide->preds = {s.pre, wide};
    IRBuilder loop(f, wide);
    Inst* pos = loop.make(Op::Phi, Ty::I32, {s.index});
    Inst* left = loop.make(Op::Phi, Ty::I32, {s.count});
    auto address = [&](Inst* i) { return loop.make(Op::Add, Ty::I64, {s.base, loop.make(Op::ZExt, Ty::I64, {i})}); };
    Inst* src = address(loop.make(Op::Sub, Ty::I32, {pos, d}));
    Inst* word = loop.load(Ty::I64, Ty::I64, src);
    word->set_align(1);
    Inst* end = loop.make(Op::Add, Ty::I32, {pos, loop.constant(Ty::I32, 8)});
    // The following byte is guaranteed to be written. Initialize its
    // word before the wide store so any partial prefix is restored.
    Inst* lane = loop.make(Op::And, Ty::I32, {end, loop.constant(Ty::I32, -4)});
    loop.store(Ty::I32, address(lane), loop.constant(Ty::I32, 0))->set_align(1);
    loop.store(Ty::I64, address(pos), word)->set_align(1);
    Inst* remain = loop.make(Op::Add, Ty::I32, {left, loop.constant(Ty::I32, -8)});
    loop.end(loop.cmp(Op::Ugt, remain, loop.constant(Ty::I32, 8)), wide, head);
    add_operand(pos, end);
    add_operand(left, remain);
    head->preds.push_back(wide);
    add_operand(cursor, end);
    add_operand(count, remain);
    compute_rpo(f);
    compute_dominators(f);
}

// Two separate packed byte reads, with all original i32 index wraps.
// Peel the initial comparison so immediate mismatches avoid the loop.
inline void peel(Function& f) {
    using BitWindow::right;
    for (Block* b : f.blocks) {
        if (b->preds.size() != 2 || b->count_leading(Op::Phi) != 1 || b->terminator()->op != Op::CondBr) continue;
        Inst *k = b->insts[0], *ne = b->terminator()->ops[0];
        if (k->ty != Ty::I32 || !k->ops[0]->is_const(0) || ne->op != Op::Ne) continue;
        Block *pre = b->preds[0], *step = b->succs[1], *out = b->succs[0];
        if (pre->terminator()->op != Op::Br || !dominates(pre, b) || step->preds.size() != 1 ||
            out->preds.size() != 1 || step->terminator()->op != Op::CondBr || out->terminator()->op != Op::Br)
            continue;
        Block *latch = step->succs[0], *done = step->succs[1], *join = out->succs[0];
        if (latch != b->preds[1] || latch->preds.size() != 1 || latch->terminator()->op != Op::CondBr ||
            latch->succs[0] != b || latch->succs[1] != done || done->preds.size() != 2 ||
            done->terminator()->op != Op::Br || done->succs[0] != join || join->preds.size() != 2 ||
            join->count_leading(Op::Phi) != 1 || join->terminator()->op != Op::CondBr)
            continue;
        Inst *inc = k->ops[1], *cap = step->terminator()->ops[0], *bound = latch->terminator()->ops[0];
        if (!right(inc, Op::Add, 1) || inc->ops[0] != k || cap->op != Op::Ult || cap->ops[0] != inc ||
            !cap->ops[1]->is_const() || cap->ops[1]->imm < 2 || cap->ops[1]->imm > 32767 || bound->op != Op::Ult ||
            bound->ops[0]->op != Op::Add || bound->ops[0]->ops[1] != inc)
            continue;
        Inst *start = bound->ops[0]->ops[0], *end = bound->ops[1];
        Inst *result = join->insts[0], *test = join->terminator()->ops[0];
        Block* skip = join->succs[1];
        if (start->ty != Ty::I32 || end->ty != Ty::I32 || result->ops[pred_index(join, out)] != k ||
            result->ops[pred_index(join, done)] != inc || test->op != Op::Uge || test->ops[0] != result ||
            !test->ops[1]->is_const() || u32(test->ops[1]->imm) < 2 || skip->count_leading(Op::Phi) ||
            dominates(join, skip))
            continue;
        auto stable = [&](Inst* x) { return x->is_const() || dominates(x->block, pre); };
        auto address = [&](Inst* x) -> Inst* {
            if (x->block != b || x->op != Op::Load || x->mem != Ty::I8 || x->mem_signed || x->ty != Ty::I32)
                return nullptr;
            Inst* a = x->ops[0];
            if (a->op != Op::Add || a->ty != Ty::I64 || !stable(a->ops[0]) || a->ops[1]->op != Op::ZExt)
                return nullptr;
            Inst* off = a->ops[1]->ops[0];
            if (off->op != Op::Add || off->ty != Ty::I32 || off->ops[1] != k || !stable(off->ops[0])) return nullptr;
            return a;
        };
        Inst *a = address(ne->ops[0]), *z = address(ne->ops[1]);
        if (!a || !z || !stable(start) || !stable(end)) continue;
        bool clean = true;
        for (Block* bb : {b, step, latch, out, done, join})
            for (Inst* i : bb->insts) {
                if (i == ne->ops[0] || i == ne->ops[1] || i == k || i == result || i == bb->terminator()) continue;
                if (i->op != Op::Const && i->op != Op::Add && i->op != Op::ZExt && i->op != Op::Ne &&
                    i->op != Op::Ult && i->op != Op::Uge)
                    clean = false;
            }
        if (!clean) continue;
        pre->take_last();
        IRBuilder ib(f, pre);
        auto first = [&](Inst* p) {
            Inst* off = ib.make(Op::ZExt, Ty::I64, {p->ops[1]->ops[0]->ops[0]});
            Inst* addr = ib.make(Op::Add, Ty::I64, {p->ops[0], off});
            Inst* load = ib.load(Ty::I32, Ty::I8, addr);
            load->set_align(1);
            return load;
        };
        Inst *x = first(a), *y = first(z);
        Inst* one = ib.constant(Ty::I32, 1);
        Inst* after = ib.make(Op::Add, Ty::I32, {start, one});
        Inst* eq = ib.cmp(Op::Eq, x, y);
        Inst* more = ib.cmp(Op::Ult, after, end);
        Block* bounds = f.new_block();
        ib.end(ib.make(Op::And, Ty::I32, {eq, more}), bounds, skip);
        skip->preds.push_back(pre);
        bounds->preds = {pre};
        IRBuilder limit(f, bounds);
        Inst* rem = limit.make(Op::Sub, Ty::I32, {end, after});
        Inst* max = limit.constant(Ty::I32, cap->ops[1]->imm - 1);
        Inst* rest = limit.select(limit.cmp(Op::Ult, rem, max), rem, max);
        Inst* stop = limit.make(Op::Add, Ty::I32, {rest, one});
        limit.end(nullptr, b);
        b->preds.set(0, bounds);
        set_operand(k, 0, one);
        // Do not change any other uses of the original cap comparison.
        auto tail = IRBuilder(f).before(step->terminator());
        set_operand(step->terminator(), 0, tail.cmp(Op::Ult, inc, stop));
        set_operand(latch->terminator(), 0, IRBuilder(f).before(latch->terminator()).constant(Ty::I32, 1));
        fold_constant_branches(f);
        eliminate_dead_code(f);
        compute_rpo(f);
        compute_dominators(f);
        break;
    }
}

// Canonicalize split byte reversals after the shared packed pass.
// ((RBIT(x) >> 24) << 8) >> 7 contributes bits 8..1. The
// independently extracted ninth input bit supplies bit zero.
inline void reverse_fields(Function& f) {
    using BitWindow::right;
    bool changed = false;
    for (Inst* i : insts_of(f)) {
        if (i->ty != Ty::I32 || (i->op != Op::Or && i->op != Op::Shr)) continue;
        Inst* part = i->op == Op::Or ? i->ops[0] : i;
        if (part->ty != Ty::I32 || part->op != Op::Shr || !part->ops[1]->is_const() ||
            !right(part->ops[0], Op::Shl, 8))
            continue;
        Inst* byte = part->ops[0]->ops[0];
        if (byte->ty != Ty::I32 || !right(byte, Op::Shr, 24) || byte->ops[0]->op != Op::GOp ||
            byte->ops[0]->imm != i64(GOpKind::BitReverse))
            continue;
        Inst* rev = byte->ops[0];
        if (rev->ty != Ty::I32 || rev->ops[0]->ty != Ty::I32) continue;
        i64 n = part->ops[1]->imm;
        if (part != i) {
            Inst* bit = i->ops[1];
            if (n != 7 || !right(bit, Op::And, 1) || !right(bit->ops[0], Op::Shr, 8) ||
                bit->ops[0]->ops[0] != rev->ops[0])
                continue;
        } else if (n < 8 || n > 15)
            continue;
        set_form(i, Op::Shr, {rev, IRBuilder(f).before(i).constant(Ty::I32, 16 + n)});
        i->drop_ub_flags();
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
}

inline void lower(Function& f, Vec<u16>& table) {
    reverse_fields(f);
#ifdef FTL_A64_TINY
    merge_fields(f);
#endif
    Vec<Inst*> stores;
    IA32::byte_or(f, stores);
    MCU::ForwardCopy copy{};
    MCU::lower_appends(f, stores, true, &copy);
    copy_chunks(f, copy);
    if (!table.empty()) {
        IA32::split_ranges(f);
#ifdef FTL_A64_TINY
        compact(f, table);
#endif
    }
    shifts(f);
    compute_rpo(f);
    compute_dominators(f);
    peel(f);
    bool changed = false;
    for (Inst* i : insts_of(f)) {
        if (i->op != Op::Ugt || !i->ops[1]->is_const()) continue;
        Inst* x = i->ops[0];
        if (x->ty != Ty::I32 || x->op != Op::Add || !x->ops[1]->is_const() || x->ops[0]->op != Op::And ||
            !x->ops[0]->ops[1]->is_const())
            continue;
        u32 add = u32(x->ops[1]->imm), limit = u32(i->ops[1]->imm);
        if (add > limit || u32(x->ops[0]->ops[1]->imm) > ~add) continue;
        set_operand(i, 0, x->ops[0]);
        set_operand(i, 1, IRBuilder(f).before(i).constant(Ty::I32, limit - add));
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
    compute_rpo(f);
    if (verify_enabled()) {
        compute_dominators(f);
        verify(f);
        verify_dominance(f, "packed64");
    }
}
} // namespace Ftl::Backend::Packed64
