// MIT License, see LICENSE
#pragma once
#include "ir/passes.h"
#include "arch/word_loops.h"

namespace Ftl::Backend::ScaledAccess {
using namespace IR;
using WordLoops::rhs;

// Prove that scaling a selected 32-bit subscript by two cannot wrap.
inline bool narrow(Inst* i) {
    if (i->ty != Ty::I32) return false;
    if (i->op == Op::Shr && i->ops[1]->is_const() && i->ops[1]->imm > 0 && i->ops[1]->imm < 32) return true;
    return i->op == Op::And && i->ops[1]->is_const() && i->ops[1]->imm >= 0;
}
// A masked probe can leave on either the sentinel or a key match.
// Preserve both short-circuit branches and every individual load guard.
inline void group_retries(Function& f) {
    for (Block* loop : f.blocks) {
        if (loop->preds.size() != 2 || loop->succs.size() != 2 || loop->in_handler ||
            loop->insts.size() > 16 || loop->count_leading(Op::Phi) != 1 || loop->terminator()->op != Op::CondBr)
            continue;
        Block *test = loop->succs[0], *end = loop->succs[1];
        if (test == end || test == loop || test != loop->preds[1] || test->preds.size() != 1 || test->succs.size() != 2 ||
            test->succs[0] != loop || test->succs[1] != end || test->insts.size() != 2 || test->in_handler ||
            test->terminator()->op != Op::CondBr || end->count_leading(Op::Phi) != 1 || end == loop)
            continue;
        Inst *phi = loop->insts.front(), *next = phi->ops[1], *out = end->insts.front();
        if (phi->ty != Ty::I32 || next->block != loop || next->op != Op::And || !narrow(next) ||
            !rhs(next->ops[0], Op::Add, 1) || next->ops[0]->ops[0] != phi)
            continue;
        Inst *occupied = loop->terminator()->ops[0], *diff = test->terminator()->ops[0];
        if (!rhs(occupied, Op::Ne, 0) || diff->op != Op::Ne || diff != test->insts.front()) continue;
        Inst* word = occupied->ops[0];
        if (word->op != Op::Load || word->block != loop || word->mem != Ty::I32 || diff->ops[0] != word)
            continue;
        Inst* addr = word->ops[0];
        if (addr->op != Op::Add || !rhs(addr->ops[1], Op::Shl, 3)) continue;
        Inst* ext = addr->ops[1]->ops[0];
        if (ext->op != Op::ZExt || ext->ops[0] != next) continue;
        for (Inst* op : loop->insts)
            if (op != phi && op != word && op != loop->terminator() && !is_pure(op->op)) return;
        for (usize j = 0; j < end->preds.size(); ++j)
            if ((end->preds[j] == loop || end->preds[j] == test) && out->ops[j] != next) return;
        for (Inst* u : insts_of(f))
            if (u->block != loop && u->block != test && u != out)
                for (Inst* op : u->ops)
                    if (op->block == loop || op->block == test) return;
        Block* prev = test;
        Inst* slot = next;
        Block* pre = loop->preds[0];
        if (pre->preds.size() != 1 || pre->insts.size() != 1 || pre->terminator()->op != Op::Br) return;
        // Test a first-slot match before checking the sentinel. Both
        // predicates must be private and select the same exit value.
        Block* cmp = pre->preds[0];
        if (cmp->preds.size() == 1 && cmp->insts.size() == 2 && cmp->terminator()->op == Op::CondBr &&
            cmp->succs[0] == pre && cmp->succs[1] == end) {
            Block* first = cmp->preds[0];
            Inst* cb = cmp->insts.front();
            if (first->terminator()->op == Op::CondBr && first->succs[0] == cmp && first->succs[1] == end &&
                cb->op == Op::Ne && cmp->terminator()->ops[0] == cb && cb->ops[1]->block == first) {
                Inst* ca = first->terminator()->ops[0];
                if (rhs(ca, Op::Ne, 0) && ca->ops[0] == cb->ops[0] && ca->block == first &&
                    first->insts[first->insts.size() - 2] == ca &&
                    out->ops[pred_index(end, first)] == out->ops[pred_index(end, cmp)]) {
                    for (Inst* u : insts_of(f))
                        for (Inst* op : u->ops)
                            if ((op == ca && u != first->terminator()) ||
                                (op == cb && u != cmp->terminator())) return;
                    Inst* zero = ca->ops[1];
                    set_operand(ca, 1, cb->ops[1]);
                    set_operand(cb, 1, zero);
                }
            }
        }
        // Position the retry path after the common payload access.
        pre->cold = loop->cold = test->cold = true;
        // For a low-bit mask M, ((i & M) + j) & M == (i + j) & M.
        // Compute four retry indices from one origin, keeping every load
        // behind the preceding sentinel and key checks. Sparse masks
        // still need the serial recurrence.
        Inst* inc = next->ops[0];
        const bool independent = inc->block == loop && uses_in(f, inc) == 1 && is_pow2(next->ops[1]->imm + 1);
        const int probes = independent ? 4 : 3;
        for (int j = 1; j < probes; ++j) {
            Block *copy = f.new_block(), *check = f.new_block();
            copy->cold = check->cold = true;
            ValueMap vm;
            vm.set(phi, slot);
            for (Inst* op : loop->insts)
                if (op != phi) clone_mapped(f, op, copy, vm);
            for (Inst* op : test->insts) clone_mapped(f, op, check, vm);
            if (independent) {
                Inst* sum = vm.get(inc);
                sum->drop_ub_flags();
                set_operand(sum, 0, phi);
                set_operand(sum, 1, IRBuilder(f).entry_const(Ty::I32, j + 1));
            }
            copy->preds = {prev};
            copy->succs = {check, end};
            check->preds = {copy};
            check->succs = {loop, end};
            prev->succs.set(0, copy);
            slot = vm.get(next);
            for (Block* b : {copy, check}) {
                end->preds.push_back(b);
                add_operand(out, slot);
            }
            prev = check;
        }
        loop->preds.replace(test, prev);
        set_operand(phi, 1, slot);
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "masked probes");
        }
        return;
    }
}

inline void lower(Function& f) {
    Vec<Inst*> accesses;
    for (Inst* i : insts_of(f))
        if (i->op == Op::Load && i->mem == Ty::I32 && i->block->loop_depth) accesses.push_back(i);
    bool changed = false;
    for (Inst* i : accesses) {
        Inst* addr = i->ops[0];
        if (addr->op != Op::Add || addr->ty != Ty::I64 || !rhs(addr->ops[1], Op::Shl, 2)) continue;
        Inst* word = addr->ops[1]->ops[0];
        IRBuilder ib = IRBuilder(f).before(i);
        Inst* index = nullptr;
        bool odd = false;
        if (rhs(word, Op::Shl, 1))
            index = word->ops[0];
        else if (word->op == Op::ZExt && rhs(word->ops[0], Op::Add, 1) && rhs(word->ops[0]->ops[0], Op::Shl, 1)) {
            Inst* slot = word->ops[0]->ops[0]->ops[0];
            if (slot->op != Op::Phi || slot->ty != Ty::I32 || !std::all_of(slot->ops.begin(), slot->ops.end(), narrow))
                continue;
            index = ib.make(Op::ZExt, Ty::I64, {slot});
            odd = true;
        } else
            continue;
        Inst* off = ib.make(Op::Shl, Ty::I64, {index, ib.constant(Ty::I64, 3)});
        Inst* p = ib.make(Op::Add, Ty::I64, {addr->ops[0], off});
        set_operand(i, 0, odd ? ib.offset(p, 4) : p);
        changed = true;
    }
    if (changed) {
        eliminate_dead_code(f);
        if constexpr (target_os_windows) group_retries(f);
    }
}
} // namespace Ftl::Backend::ScaledAccess
