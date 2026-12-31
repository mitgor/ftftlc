// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::MCU {
using namespace IR;

// A four-word zero fill after induction narrowing. No live-outs,
// additional memory effects, or dependence on the order of stores.
inline Inst *zero_fill(Function &f, Block *b, unsigned &trips, unsigned alignment = 4) {
    using BitWindow::right;
    if (b->preds.size() != 2 || b->preds[1] != b || b->terminator()->op != Op::CondBr ||
        b->succs[0] != b || b->count_leading(Op::Phi) != 1) return nullptr;
    Inst *k = b->insts[0], *test = b->terminator()->ops[0];
    if (k->ty != Ty::I32 || !k->ops[0]->is_const(0) || !right(k->ops[1], Op::Add, 4) ||
        k->ops[1]->ops[0] != k || test->op != Op::Slt || test->ops[0] != k->ops[1] ||
        !test->ops[1]->is_const()) return nullptr;
    i64 limit = test->ops[1]->imm;
    if (limit < 32 || limit > 65536) return nullptr;
    Inst *addr = nullptr;
    unsigned stores = 0;
    for (Inst *i : b->insts) {
        if (i == k) continue;
        switch (i->op) {
        case Op::Const: case Op::ZExt: case Op::Add: case Op::Shl:
        case Op::Slt: case Op::CondBr: break;
        case Op::Store:
            if (i->mem != Ty::I64 || !i->ops[1]->is_const(0) || i->align() < alignment) return nullptr;
            if (++stores == 1) addr = i->ops[0];
            else if (!right(i->ops[0], Op::Add, 8) || i->ops[0]->ops[0] != addr) return nullptr;
            break;
        default: return nullptr;
        }
    }
    if (stores != 2 || addr->op != Op::Add || addr->ty != Ty::I64 ||
        !right(addr->ops[1], Op::Shl, 2)) return nullptr;
    Inst *base = addr->ops[0], *z = addr->ops[1]->ops[0];
    if (base->block == b || z->op != Op::ZExt || z->ops[0] != k) return nullptr;
    for (Inst *i : insts_of(f))
        if (i->block != b)
            for (Inst *v : i->ops)
                if (v->block == b && !v->is_const()) return nullptr;
    trips = unsigned((limit + 3) / 4);
    return base;
}

// If the only operation after the scan is a minimum-length test,
// skip it on early exits whose length is known to be 0 or 1. The
// destination must already be reachable without the join and must
// have no incoming phi values. Thus no join definition is required.
inline Block *short_prefix(const ByteScan &s) {
    Block *join = s.join;
    if (join->terminator()->op != Op::CondBr) return nullptr;
    Inst *cmp = join->terminator()->ops[0];
    if (cmp->op != Op::Uge || cmp->ops[0] != s.result || !cmp->ops[1]->is_const() ||
        u32(cmp->ops[1]->imm) < 2) return nullptr;
    for (Inst *i : join->insts)
        if (i != cmp && i != s.result && i != join->terminator() && !i->is_const()) return nullptr;
    Block *out = join->succs[1];
    if (out->count_leading(Op::Phi) || dominates(join, out) || s.removed(out)) return nullptr;
    return out;
}

} // namespace Ftl::Backend::MCU
