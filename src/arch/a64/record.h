// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::Record {
using namespace IR;
using WordLoops::rhs;

// Find the first word of the same two-word record on each incoming path.
inline Inst* address(Block* pred, Inst* base, Inst* slot) {
    if (slot->ty != Ty::I32 || slot->block != pred) return nullptr;
    for (Inst* i : pred->insts) {
        if (i->op != Op::Load || i->mem != Ty::I32) continue;
        Inst* p = i->ops[0];
        if (p->block != pred || p->op != Op::Add || p->ty != Ty::I64 || p->ops[0] != base ||
            !rhs(p->ops[1], Op::Shl, 2))
            continue;
        Inst* word = p->ops[1]->ops[0];
        if (!rhs(word, Op::Shl, 1)) continue;
        Inst* ext = word->ops[0];
        if (ext->op == Op::ZExt && ext->ops[0] == slot) return p;
    }
    return nullptr;
}

inline void lower(Function& f) {
    for (Inst* load : insts_of(f)) {
        if (load->op != Op::Load || load->mem != Ty::I32) continue;
        Inst* index = WordLoops::index_of(load->ops[0]);
        if (!index || !rhs(index, Op::Add, 1) || !rhs(index->ops[0], Op::Shl, 1)) continue;
        Inst* slot = index->ops[0]->ops[0];
        if (slot->op != Op::Phi || slot->block != load->block || slot->ops.size() != 2) continue;
        Inst* base = load->ops[0]->ops[0];
        Inst* a = address(slot->block->preds[0], base, slot->ops[0]);
        Inst* b = address(slot->block->preds[1], base, slot->ops[1]);
        if (!a || !b || a == b) continue;
        unsigned first = slot->ops[0]->op == Op::Shr ? 0 : 1;
        Inst* initial = slot->ops[first];
        Inst* probe = slot->ops[1 - first];
        // The indices must fit 29 bits so the shift to a byte offset
        // is exact. The mask discards any carry from the increment.
        if (initial->op != Op::Shr || !initial->ops[1]->is_const() || initial->ops[1]->imm < 3 ||
            initial->ops[1]->imm >= 32 || probe->op != Op::And || !probe->ops[1]->is_const() ||
            u32(probe->ops[1]->imm) > 0x1fffffffu || !rhs(probe->ops[0], Op::Add, 1))
            continue;
        Inst* phi = probe->ops[0]->ops[0];
        if (phi->op != Op::Phi || phi->ops.size() != 2 || phi->block != probe->block || phi->ops[0] != initial ||
            phi->ops[1] != probe || base->op != Op::Arg)
            continue;
        Block *loop = probe->block, *end = slot->block;
        if (loop->preds.size() != 2 || loop->preds[1] != loop || loop->succs.size() != 2 || loop->succs[0] != loop ||
            loop->succs[1] != end || loop->terminator()->op != Op::CondBr || initial->block == loop ||
            base->block != f.blocks[0] || loop->in_handler)
            continue;
        Inst* init_addr = first ? b : a;
        Inst* loop_addr = first ? a : b;
        auto start = IRBuilder(f).before(init_addr);
        Inst* init_off = start.make(Op::Shl, Ty::I32, {initial, start.constant(Ty::I32, 3)});
        Inst* byte = IRBuilder(f).after_phis(probe->block).make(Op::Phi, Ty::I32, {init_off});
        auto body = IRBuilder(f).before(loop_addr);
        Inst* sum = body.make(Op::Add, Ty::I32, {byte, body.constant(Ty::I32, 8)});
        Inst* next = body.make(Op::And, Ty::I32, {sum, body.constant(Ty::I32, 8 * probe->ops[1]->imm)});
        add_operand(byte, next);
        set_operand(init_addr, 1, start.make(Op::ZExt, Ty::I64, {init_off}));
        set_operand(loop_addr, 1, body.make(Op::ZExt, Ty::I64, {next}));
        Inst* selected = IRBuilder(f)
                             .after_phis(slot->block)
                             .make(Op::Phi, Ty::I32, {first ? next : init_off, first ? init_off : next});
        Inst* value = IRBuilder(f).before_terminator(f.blocks[0]).offset(base, 4);
        auto result = IRBuilder(f).before(load);
        set_operand(load, 0, result.make(Op::Add, Ty::I64, {value, result.make(Op::ZExt, Ty::I64, {selected})}));
        eliminate_dead_code(f);
        // Keep a single scaled recurrence. Clone only small, read-only
        // probes with one live-out. Every load retains its own guard.
        if (loop->insts.size() > 20 || loop->count_leading(Op::Phi) != 1 || end->count_leading(Op::Phi) != 1) return;
        for (Inst* op : loop->insts)
            if (op != byte && op != loop->terminator() && op->op != Op::Load && !is_pure(op->op)) return;
        for (Inst* u : insts_of(f))
            if (u->block != loop && u != selected)
                for (Inst* op : u->ops)
                    if (op->block == loop) return;
        // Lay out the first hit and payload store contiguously. Send
        // only nonzero mismatches to the out-of-line retry group.
        loop->hint_cold = true;
        Block* prev = loop;
        Inst* offset = next;
        constexpr int probes = 5;
        for (int j = 1; j < probes; ++j) {
            Block* copy = f.new_block();
            copy->hint_cold = true;
            ValueMap vm;
            vm.set(byte, offset);
            for (Inst* op : loop->insts)
                if (op != byte) clone_mapped(f, op, copy, vm);
            copy->preds = {prev};
            copy->succs = {loop, end};
            prev->succs.set(0, copy);
            end->preds.push_back(copy);
            offset = vm.get(next);
            add_operand(selected, offset);
            prev = copy;
        }
        loop->preds.replace(loop, prev);
        set_operand(byte, 1, offset);
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "probe");
        }
        return;
    }
}
} // namespace Ftl::Backend::Record
