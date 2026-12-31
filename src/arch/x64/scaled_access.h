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
    if (changed) eliminate_dead_code(f);
}
} // namespace Ftl::Backend::ScaledAccess
