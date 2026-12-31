// MIT License, see LICENSE
#pragma once
#include "ir/cfg.h"

namespace Ftl::Backend::IA32 {
using namespace IR;

// The low path and the path above the sentinel can reconverge at
// another unsigned comparison with that sentinel. Bypass it for both.
// Keep the original phi input for each arm, including loop backedges.
inline void thread_split(Function &f, Block *c, Block *small, Inst *eq) {
    Block *join = c->succs[1];
    if (join->preds.size() != 2 || join->terminator()->op != Op::CondBr) return;
    Block *lower = join->preds[0] == c ? join->preds[1] : join->preds[0];
    Block *above = join->succs[0], *next = join->succs[1];
    if (lower->terminator()->op != Op::Br || !dominates(small, lower) ||
        above->preds.size() != 1 || above == next || next == join || next == lower) return;
    Inst *cmp = join->terminator()->ops[0];
    if (cmp->op != Op::Ugt || cmp->ops[0] != eq->ops[0] || !cmp->ops[1]->is_const(eq->ops[1]->imm))
        return;
    for (Inst *i : join->insts)
        if (!i->is_const() && i->op != Op::Phi && i != cmp && i != join->terminator()) return;
    usize edge = pred_index(next, join), input = pred_index(join, lower);
    for (Inst *i : insts_of(f)) {
        if (i == join->terminator()) continue;
        for (usize j = 0; j < i->ops.size(); ++j) {
            Inst *v = i->ops[j];
            if (v->is_const() || v->block != join) continue;
            if (v->op != Op::Phi) return;
            if (i->block == next && i->op == Op::Phi && j == edge) continue;
            Block *use = i->op == Op::Phi ? i->block->preds[j] : i->block;
            if (!dominates(above, use)) return;
        }
    }
    for (Inst *phi : next->phis()) {
        Inst *v = phi->ops[edge];
        if (v->block == join && v->op == Op::Phi) set_operand(phi, edge, v->ops[input]);
    }
    next->preds.set(edge, lower);
    lower->succs = {next};
    remove_pred(join, lower);
    join->take_last();
    IRBuilder(f, join).end(nullptr, above);
    eliminate_dead_code(f);
    compute_rpo(f);
    compute_dominators(f);
}

// A paired lookup often feeds an equality sentinel, an upper rejection
// bound, then a split at the same sentinel. Test the large low range
// first. Neither of the other tests can match anything in that range.
inline void split_ranges(Function &f) {
    Vec<u32> uses;
    count_operand_uses(f, uses);
    auto test = [&](Block *b, Op op) -> Inst * {
        if (b->terminator()->op != Op::CondBr || b->succs[0] == b->succs[1]) return nullptr;
        Inst *v = b->terminator()->ops[0];
        if (v->op != op || v->block != b || uses[v->id] != 1 || !v->ops[1]->is_const() ||
            v->ops[0]->ty != Ty::I32) return nullptr;
        return v;
    };
    for (Block *a : f.blocks) {
        Inst *eq = test(a, Op::Eq);
        if (!eq) continue;
        Block *b = a->succs[1];
        Inst *high = test(b, Op::Ugt);
        if (!high || b->preds.size() != 1 || high->ops[0] != eq->ops[0] ||
            u32(high->ops[1]->imm) < u32(eq->ops[1]->imm)) continue;
        Block *c = b->succs[1];
        Inst *low = test(c, Op::Ult);
        if (!low || c->preds.size() != 1 || low->ops[0] != eq->ops[0] ||
            low->ops[1]->imm != eq->ops[1]->imm) continue;
        auto simple = [](Block *bb, Inst *cmp) {
            for (Inst *i : bb->insts)
                if (i != cmp && i != bb->terminator() && !i->is_const()) return false;
            return true;
        };
        Block *sentinel = a->succs[0], *small = c->succs[0];
        if (!simple(b, high) || !simple(c, low) || sentinel->preds.size() != 1 || small->preds.size() != 1 ||
            small == a || sentinel == a || a == c || a == b) continue;
        // Each skipped comparison has only one use, its branch.
        eq->op = Op::Ult;
        low->op = Op::Eq;
        a->succs = {small, b};
        c->succs = {sentinel, c->succs[1]};
        small->preds = {a};
        sentinel->preds = {c};
        compute_rpo(f);
        compute_dominators(f);
        thread_split(f, c, small, low);
        break;
    }
}
} // namespace Ftl::Backend::IA32
