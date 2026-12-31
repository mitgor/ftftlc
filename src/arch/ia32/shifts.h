// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::IA32 {
using namespace IR;

// Match e = 1, then do ++e while ((x >> e) >= 2^p).
// For p >= 1 this ends by e=31 at the latest. Starting at x>>(p+1)
// and shifting one place per trip gives exactly the same exit count,
// including a zero starting value. No other loop output may escape.
inline Inst *shift_search(Function &f, Block *b, unsigned &skip) {
    if (b->preds.size() != 2 || b->preds[1] != b || b->terminator()->op != Op::CondBr ||
        b->succs[0] != b || b->succs[1] == b || b->count_leading(Op::Phi) != 1) return nullptr;
    Inst *e = b->insts[0], *inc = e->ops[1], *test = b->terminator()->ops[0];
    if (e->ty != Ty::I32 || !e->ops[0]->is_const(1) || !BitWindow::right(inc, Op::Add, 1) ||
        inc->ops[0] != e || test->op != Op::Uge || !test->ops[1]->is_const()) return nullptr;
    u32 limit = u32(test->ops[1]->imm);
    if (limit < 2 || limit > (1u << 30) || (limit & (limit - 1))) return nullptr;
    Inst *shr = test->ops[0];
    if (shr->op != Op::Shr || shr->ty != Ty::I32 || shr->ops[1] != inc ||
        shr->ops[0]->block == b) return nullptr;
    for (Inst *i : b->insts)
        if (!i->is_const() && i != e && i != inc && i != shr && i != test && i != b->terminator()) return nullptr;
    for (Inst *i : insts_of(f))
        if (i->block != b)
            for (Inst *v : i->ops)
                if (v->block == b && !v->is_const() && v != inc) return nullptr;
    skip = std::bit_width(limit);
    return shr->ops[0];
}
} // namespace Ftl::Backend::IA32
