// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::Descent {
using namespace IR;

// A short-circuit comparison of two byte strings at a common index.
struct Bytes {
    Inst *base[2]{}, *index = nullptr;

    bool match(Block* b, Inst* cmp) {
        if (b->in_handler || cmp->block != b || !is_int_compare(cmp->op)) return false;
        for (int k : {0, 1}) {
            Inst* ld = cmp->ops[k];
            if (ld->block != b || ld->op != Op::Load || ld->ty != Ty::I32 ||
                ld->mem != Ty::I8 || ld->mem_signed) return false;
            Inst* addr = ld->ops[0];
            if (addr->op != Op::Add || addr->ty != Ty::I64 || addr->ops[1]->op != Op::ZExt) return false;
            base[k] = addr->ops[0];
            Inst* pos = addr->ops[1]->ops[0];
            if (pos->ty != Ty::I32 || (index && index != pos)) return false;
            index = pos;
        }
        return true;
    }

    // Only reuse values from the very same addresses. Stop at any effect
    // between the first load and the outgoing edge, including volatile I/O.
    Inst* available(Block* b, Inst* pos) const {
        if (b->terminator()->op != Op::CondBr) return nullptr;
        Inst* c = b->terminator()->ops[0];
        Bytes prev;
        if ((c->op != Op::Eq && c->op != Op::Ne) || !prev.match(b, c) || prev.index != pos ||
            prev.base[0] != base[0] || prev.base[1] != base[1]) return nullptr;
        bool seen = false;
        for (Inst* i : b->insts) {
            seen |= i == c->ops[0] || i == c->ops[1];
            if (seen && i->op != Op::Load && i->op != Op::CondBr && !is_pure(i->op)) return nullptr;
        }
        return c;
    }

    void forward(Function& f, Block* head, Block* test, Inst* cond) {
        if (head == test || test->preds.size() < 2 || test->preds.size() > 4 ||
            !contains(test->preds, head) || !match(test, cond) || index->op != Op::Phi ||
            index->block != test || base[0]->block == test || base[1]->block == test) return;
        for (Inst* i : test->insts)
            if (i->op != Op::Phi && i->op != Op::Add && i->op != Op::ZExt && i->op != Op::Load &&
                i != cond && i != test->terminator()) return;
        for (Block* p : test->preds)
            if (p == test || p->in_handler || p->terminator()->op != Op::CondBr ||
                p->succs[0] == p->succs[1]) return;
        usize edge = pred_index(test, head);
        Inst* early = available(head, index->ops[edge]);
        if (!early) return;
        // A loop mismatch can reach the same comparison through a final
        // length check. Forward both pairs when that edge is transparent.
        if (test->preds.size() == 2) {
            Block* via = test->preds[1 - edge];
            Inst* pos = index->ops[1 - edge];
            usize phis = via->count_leading(Op::Phi);
            if (via->preds.size() == 1 && via->insts.size() == phis + 2 && is_int_compare(via->insts[phis]->op)) {
                if (pos->block == via && pos->op == Op::Phi) pos = pos->ops[0];
                Block* h = via->preds[0];
                if (Inst* late = available(h, pos)) {
                    auto merge = IRBuilder(f).after_phis(test);
                    for (int k : {0, 1}) {
                        Inst* x = early->ops[k], *y = late->ops[k];
                        if (edge) swap(x, y);
                        set_operand(cond, k, merge.make(Op::Phi, Ty::I32, {x, y}));
                    }
                    return;
                }
            }
        }
        // A longer path may write through an alias. Funnel those edges
        // through a reload block, bypassed only by the proven header edge.
        Block* slow = f.new_block();
        IRBuilder reload(f, slow);
        for (Block* p : test->preds)
            if (p != head) {
                p->succs.replace(test, slow);
                slow->preds.push_back(p);
            }
        Inst* pos = nullptr;
        for (Inst* phi : test->phis()) {
            Inst* v = reload.make(Op::Phi, phi->ty);
            for (usize n = 0; n < phi->ops.size(); ++n)
                if (n != edge) add_operand(v, phi->ops[n]);
            set_operands(phi, {phi->ops[edge], v});
            if (phi == index) pos = v;
        }
        test->preds = {head, slow};
        Inst* z = reload.make(Op::ZExt, Ty::I64, {pos});
        auto merge = IRBuilder(f).at_index(test, 0);
        for (int k : {0, 1}) {
            Inst* addr = reload.make(Op::Add, Ty::I64, {base[k], z});
            Inst* ld = reload.load(Ty::I32, Ty::I8, addr);
            set_operand(cond, k, merge.make(Op::Phi, Ty::I32, {early->ops[k], ld}));
        }
        reload.end(nullptr, test);
    }
};

// Match an ordinary store followed by a load of one child. The only
// computation we will speculate from either arm is a constant byte offset.
inline Inst* update(Block* arm, Block* join, Inst* load, Inst* offset) {
    if (arm->in_handler || arm->preds.size() != 1 || arm->succs.size() != 1 ||
        arm->succs[0] != join || arm->terminator()->op != Op::Br) return nullptr;
    Inst* store = nullptr;
    for (Inst* i : arm->insts) {
        if (i->is_const() || i == offset || i->op == Op::Br) continue;
        if (i == load && store) continue;
        if (store || i->op != Op::Store || i->mem != Ty::I32 || i->ops[0]->block == arm) return nullptr;
        store = i;
    }
    return store;
}

// Two paths link the current index into different slots, then descend
// through adjacent child words. The pair address is ready before the
// comparison. Hint that line early, but keep the selected load after the
// selected store, even when the link destination aliases the child.
inline bool convert(Function& f, Block* join, Inst* child) {
    using WordLoops::rhs;
    Inst *x = child->ops[0], *y = child->ops[1];
    if (child->ty != Ty::I32 || x->op != Op::Load || y->op != Op::Load ||
        x->mem != Ty::I32 || y->mem != Ty::I32 || x->block != join->preds[0] || y->block != join->preds[1])
        return false;
    Inst *pair = x->ops[0], *other = y->ops[0];
    if (rhs(pair, Op::Add, 4)) swap(pair, other);
    if (!rhs(other, Op::Add, 4) || other->ops[0] != pair || pair->op != Op::Add ||
        pair->ty != Ty::I64 || !rhs(pair->ops[1], Op::Shl, 3)) return false;
    Block *a = x->block, *b = y->block, *header = pair->block;
    if (a == b || header == a || header == b || header == join || header->in_handler) return false;
    Inst *sx = update(a, join, x, other), *sy = update(b, join, y, other);
    if (!sx || !sy || sx->ops[1] != sy->ops[1] || a->preds[0] != b->preds[0]) return false;
    Inst* current = sx->ops[1];
    if (current->op != Op::Phi || current->block != header || !contains(current->ops, child)) return false;
    Block* test = a->preds[0];
    Inst* br = test->terminator();
    if (test == join || test->in_handler || br->op != Op::CondBr) return false;
    Inst* cond = br->ops[0];
    if (!is_int_compare(cond->op) || cond->ops[0]->op != Op::Load || cond->ops[1]->op != Op::Load)
        return false;
    for (Inst* v : join->phis())
        if (!is_int_ty(v->ty)) return false;
    if (uses_in(f, x) != 1 || uses_in(f, y) != 1) return false;

    Bytes{}.forward(f, header, test, cond);
    if (!any_of(header->insts, is_prefetch)) {
        auto early = IRBuilder(f).at_index(header, header->index_of(pair) + 1);
        set_imm(early.make(Op::VMem, Ty::None, {pair}), 3);
    }
    for (Block* arm : {a, b})
        for (Inst* i : arm->insts)
            if (i->is_const() || i == other) {
                i->drop_ub_flags();
                test->insert_before_terminator(i);
            }
    auto ib = IRBuilder(f).before_terminator(test);
    auto choose = [&](Inst* u, Inst* v) {
        if (u == v) return u;
        return test->succs[0] == a ? ib.select(cond, u, v) : ib.select(cond, v, u);
    };
    Inst* dest = choose(sx->ops[0], sy->ops[0]);
    Inst* src = choose(x->ops[0], y->ops[0]);
    ib.store(Ty::I32, dest, current)->set_align(1);
    Inst* next = ib.load(Ty::I32, Ty::I32, src);
    next->set_align(1);
    for (Inst* v : join->phis()) {
        set_operand(v, 0, v == child ? next : choose(v->ops[0], v->ops[1]));
        erase_operand(v, 1);
    }
    set_form(br, Op::Br, {});
    test->succs = {join};
    join->preds = {test};
    for (Block* arm : {a, b}) {
        arm->truncate(0);
        arm->preds.clear();
        arm->succs.clear();
    }
    return true;
}

inline void lower(Function& f) {
    if (f.is_runtime || f.profiled) return;
    bool changed = false;
    for (usize i = 0, n = f.blocks.size(); i < n; ++i) {
        Block* b = f.blocks[i];
        if (b->preds.size() != 2 || b->in_handler || b->count_leading(Op::Phi) > 6) continue;
        for (Inst* v : b->phis())
            if (convert(f, b, v)) {
                changed = true;
                break;
            }
    }
    if (!changed) return;
    f.cfg_changed();
    remove_unreachable(f);
    eliminate_dead_code(f);
    simplify_cfg(f);
    compute_rpo(f);
    compute_dominators(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "paired descent");
    }
}
} // namespace Ftl::Backend::Descent
