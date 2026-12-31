// MIT License, see LICENSE
#pragma once
#include "ir/cfg.h"
#include "ir/passes.h"
#include "ir/util.h"

namespace Ftl::Backend::MCU {
using namespace IR;

// Packed-byte recognition exposes base + zext(start + index) after LICM.
// On ILP32, only the low 32 address bits reach the load. Hoist the
// invariant sum even when start + index would wrap. Never change any
// other use of that 64-bit expression, particularly an integer comparison.
inline void hoist_byte_bases(Function& f) {
    compute_rpo(f);
    compute_dominators(f);
    Vec<Inst*> loads;
    for (Inst* i : insts_of(f))
        if (i->op == Op::Load && i->mem == Ty::I8) loads.push_back(i);
    bool changed = false;
    for (Inst* i : loads) {
        Block* b = i->block;
        if (b->preds.size() != 2 || !dominates(b, b->preds[1])) continue;
        Block* pre = b->preds[0];
        if (pre->succs.size() != 1 || pre == b || !dominates(pre, b)) continue;
        Inst* addr = i->ops[0];
        if (addr->op != Op::Add || addr->ty != Ty::I64 || addr->ops[1]->op != Op::ZExt) continue;
        Inst* base = addr->ops[0];
        Inst* sum = addr->ops[1]->ops[0];
        if (sum->op != Op::Add || sum->ty != Ty::I32) continue;
        Inst *start = sum->ops[0], *idx = sum->ops[1];
        if (idx->op != Op::Phi || idx->block != b || start->is_const() || base->is_const()
            || !dominates(start->block, pre) || !dominates(base->block, pre)) continue;
        IRBuilder setup = IRBuilder(f).before(pre->terminator());
        Inst* offset = setup.make(Op::ZExt, Ty::I64, {start});
        Inst* origin = setup.make(Op::Add, Ty::I64, {base, offset});
        IRBuilder loop = IRBuilder(f).before(i);
        Inst* step = loop.make(Op::ZExt, Ty::I64, {idx});
        set_operand(i, 0, loop.make(Op::Add, Ty::I64, {origin, step}));
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
}
} // namespace Ftl::Backend::MCU
