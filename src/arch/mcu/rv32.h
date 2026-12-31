// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::MCU {
using namespace IR;

// Wide induction variables from the shared optimizer otherwise force
// an extra carry chain on 32-bit MCUs. A constant positive step and signed
// bound prove that every value through the first failing test fits i32.
inline void narrow_counted_loops(Function& f) {
    bool changed = false;
    for (Block* b : f.blocks) {
        if (b->preds.size() != 2 || b->preds[1] != b || b->terminator()->op != Op::CondBr ||
            b->succs[0] != b || b->succs[1] == b) continue;
        Inst* cmp = b->terminator()->ops[0];
        if (cmp->op != Op::Slt || !cmp->ops[1]->is_const() || cmp->ops[0]->ty != Ty::I64) continue;
        Inst* inc = cmp->ops[0];
        if (inc->op != Op::Add || !inc->ops[1]->is_const()) continue;
        Inst* phi = inc->ops[0];
        if (inc->block != b || cmp->block != b || phi->op != Op::Phi || phi->block != b ||
            !phi->ops[0]->is_const(0) || phi->ops[1] != inc) continue;
        i64 limit = cmp->ops[1]->imm, step = inc->ops[1]->imm;
        if (limit <= 0 || step <= 0 || limit > 0x7fffffff || step > 0x80000000LL - limit) continue;
        i64 end = (limit + step - 1) / step * step;
        Block* exit = b->succs[1];
        if (exit->preds.size() == 1 && exit->terminator()->op == Op::CondBr) {
            Inst* test = exit->terminator()->ops[0];
            if (test->op == Op::Slt && test->ops[0] == inc && test->ops[1]->is_const()) {
                auto ib = IRBuilder(f).before(exit->terminator());
                set_operand(exit->terminator(), 0, ib.constant(Ty::I32, end < test->ops[1]->imm));
            }
        }
        // Recreate both wide values for any non-loop-control users.
        auto ib = IRBuilder(f).after_phis(b);
        phi->ty = inc->ty = Ty::I32;
        set_operand(phi, 0, ib.entry_const(Ty::I32, 0));
        set_operand(inc, 1, ib.constant(Ty::I32, step));
        set_operand(cmp, 1, ib.constant(Ty::I32, limit));
        Inst* wide = ib.make(Op::ZExt, Ty::I64, {phi});
        Inst* ahead = ib.make(Op::Add, Ty::I64, {wide, ib.constant(Ty::I64, step)});
        for (Inst* u : insts_of(f)) {
            if (u == inc || u == phi || u == wide || u == cmp) continue;
            for (usize k = 0; k < u->ops.size(); ++k) {
                if (u->ops[k] == phi) set_operand(u, k, wide);
                if (u->ops[k] == inc) set_operand(u, k, ahead);
            }
        }
        changed = true;
    }
    if (changed) {
        fold_constant_branches(f);
        eliminate_dead_code(f);
        compute_rpo(f);
        compute_dominators(f);
    }
}

// Fold into the selected LBU, L8UI or LDRB displacement. The
// non-address uses of the added index retain the original i32 wrap.
inline void fold_offsets(Function& f, i64 min_offset, i64 max_offset) {
    Vec<Inst*> loads;
    for (Inst* i : insts_of(f))
        if (i->op == Op::Load && i->mem == Ty::I8) loads.push_back(i);
    for (Inst* i : loads) {
        Inst* a = i->ops[0];
        if (a->op != Op::Add || a->ty != Ty::I64 || a->ops[1]->op != Op::ZExt) continue;
        Inst* sum = a->ops[1]->ops[0];
        if (sum->op != Op::Add || sum->ty != Ty::I32 || !sum->ops[1]->is_const()) continue;
        i64 delta = sum->ops[1]->imm;
        if (delta < min_offset || delta > max_offset) continue;
        auto ib = IRBuilder(f).before(i);
        Inst* off = ib.make(Op::ZExt, Ty::I64, {sum->ops[0]});
        Inst* addr = ib.make(Op::Add, Ty::I64, {a->ops[0], off});
        set_operand(i, 0, ib.offset(addr, delta));
    }
    eliminate_dead_code(f);
}
// If the true branch establishes x < N and every x+C lands in one
// 256-byte page, the high bits are constant and the low byte needs
// no mask. Reject any interval crossing a page or the 32-bit boundary.
inline bool byte_page(Inst* value, u32& page) {
    if (value->ty != Ty::I32 || value->op != Op::Add || !value->ops[1]->is_const()) return false;
    Block* b = value->block;
    if (b->preds.size() != 1) return false;
    Block* p = b->preds[0];
    if (p->terminator()->op != Op::CondBr || p->succs[0] != b || p->succs[1] == b) return false;
    Inst* test = p->terminator()->ops[0];
    if (test->op != Op::Ult || test->ops[0] != value->ops[0] || !test->ops[1]->is_const()) return false;
    u32 start = u32(value->ops[1]->imm), limit = u32(test->ops[1]->imm);
    if (!limit || limit > 256 - (start & 255)) return false;
    page = start >> 8;
    return true;
}
} // namespace Ftl::Backend::MCU
