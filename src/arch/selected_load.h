// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::SelectedLoad {
using namespace IR;

#ifdef FTL_ARCH_A64
// Keep the single-child case out of the steady-state descent. The entry
// guard proves first < bound, so bound - 1 cannot underflow. Stay in
// this loop only while both children are valid. On leaving it check the
// original bound before resuming the fully guarded loop.
inline void paired_descent(Function& f, Block* pre, Block* test, Block* both, Block* single, Block* join,
                           Block* latch, Block* exit, Inst* first, Inst* bound, Inst* child, Inst* pick) {
    Vec<Block*> map(f.blocks.size(), nullptr);
    ValueMap vm(usize(f.next_id));
    clone_region(f, {test, both, join, latch}, map, vm);
    Block *hot = map[test->id], *back = map[latch->id], *finish = f.new_block();
    for (Block* from : {join, latch}) {
        usize edge = pred_index(exit, from);
        exit->preds.push_back(from == join ? map[join->id] : finish);
        for (Inst* i : exit->phis()) add_operand(i, vm.get(i->ops[edge]));
    }
    pre->take_last();
    IRBuilder setup(f, pre);
    Inst* limit = setup.make(Op::Add, Ty::I32, {bound, setup.constant(Ty::I32, -1)});
    setup.end(setup.cmp(Op::Ult, first, limit), hot, test);
    remove_pred(map[join->id], single);
    hot->take_last();
    Block* pair = map[both->id];
    IRBuilder(f, hot).end(nullptr, pair);
    // Issue the two child loads together. Form both prospective indices
    // before comparing the loaded words, then let the child selection
    // consume the old index before CSINC writes its next value.
    Inst *left = vm.get(child), *chosen = vm.get(pick);
    auto calc = IRBuilder(f).before(chosen->ops[0]);
    Inst* twice = calc.make(Op::Shl, Ty::I32, {left, calc.constant(Ty::I32, 1)});
    Inst* lo = calc.make(Op::Add, Ty::I32, {twice, calc.constant(Ty::I32, 1)});
    Inst* hi = calc.make(Op::Add, Ty::I32, {twice, calc.constant(Ty::I32, 3)});
    Inst* next = IRBuilder(f).at_index(pair, pair->index_of(chosen) + 1).select(chosen->ops[0], hi, lo);
    set_operand(left, 1, next);
    back->take_last();
    IRBuilder loop(f, back);
    loop.end(loop.cmp(Op::Ult, next, limit), hot, finish);
    finish->preds = {back};
    IRBuilder rest(f, finish);
    // The pair test already established next >= bound - 1. Reuse
    // its flags for the equality case, the only possible single child.
    single->hint_cold = true;
    rest.end(rest.cmp(Op::Eq, next, limit), test, exit);
    test->preds.push_back(finish);
    for (Inst* i : test->phis()) add_operand(i, vm.get(i)->ops[1]);
    f.cfg_changed();
    compute_rpo(f);
    compute_dominators(f);
    simplify_cfg(f);
}
#endif

// Share the checked left index between iterations. x64 dispatches to
// a branch for smaller heaps. Apple Silicon keeps both selects.
inline void tree(Function& f, Block* test, Block* single, Block* both, Block* join, Inst* idx, Inst* value, Inst* pick,
                 Inst* a, Inst* b, usize k) {
    using WordLoops::rhs;
    if (test->preds.size() != 2 || test->count_leading(Op::Phi) != 1 || join->terminator()->op != Op::CondBr ||
        join->count_leading(Op::Phi) != 2)
        return;
    Block *pre = test->preds[0], *latch = test->preds[1], *exit = join->succs[0];
    if (pre->terminator()->op != Op::Br || latch->preds.size() != 1 || latch->preds[0] != join ||
        latch->terminator()->op != Op::CondBr || latch->succs[0] != test || latch->succs[1] != exit ||
        join->succs[1] != latch)
        return;
    Inst *cmp = test->terminator()->ops[0], *root = test->insts.front(), *left = pick->ops[2], *right = pick->ops[1];
    if (cmp->op != Op::Ult || cmp->ops[0] != right || !rhs(left, Op::Add, 1) || !rhs(right, Op::Add, 2) ||
        left->ops[0] != right->ops[0] || !rhs(left->ops[0], Op::Shl, 1) || left->ops[0]->ops[0] != root ||
        root->ops[1] != idx)
        return;
    if (left->block != test || right->block != test || root->ty != Ty::I32 || test->succs[0] != both) return;
    Inst* bound = cmp->ops[1];
    // Confirm a shrinking bound and dispatch on its current value.
    if (bound->op != Op::Phi || bound->ops.size() != 2) return;
    Inst* n = bound->ops[0];
    if (n->op != Op::Phi || n->ops.size() != 2 || n->ops[1] != bound || n->ops[0]->op != Op::Arg ||
        !rhs(bound->ops[1], Op::Add, -1) || bound->ops[1]->ops[0] != n)
        return;
    if (bound->ty != Ty::I32) return;
    // Bound the cloned region and exclude instructions with implicit
    // control flow or live-outs that would need a new merge.
    Vec<Block*> body = {test, single, both, join, latch};
    auto inside = [&](Block* p) { return contains(body, p); };
    if (inside(pre) || inside(exit) || pre == exit || inside(bound->block) || !dominates(bound->block, pre)) return;
    for (Block* p : body) {
        if (p->insts.size() > 32 || p->in_handler) return;
        for (Inst* i : p->insts) {
#ifdef FTL_ARCH_X64
            // The upstream tree pass now inserts prefetch hints in the header.
            // Only the one-operand hint is safe here, not general VMem operations.
            if (p == test && is_prefetch(i)) continue;
#endif
            if (!is_pure(i->op) && i->op != Op::Load && i->op != Op::Store && i->op != Op::Phi && i != p->terminator())
                return;
        }
    }
    for (Inst* i : insts_of(f))
        if (!inside(i->block))
            for (usize j = 0; j < i->ops.size(); ++j)
                if (inside(i->ops[j]->block) && (i->block != exit || i->op != Op::Phi || !inside(exit->preds[j])))
                    return;
#ifdef FTL_ARCH_X64
    bool peeled_leaf = false;
    Vec<Block*> map(f.blocks.size(), nullptr);
    ValueMap vm(usize(f.next_id));
    clone_region(f, body, map, vm);
    // Keep hints in the large-tree clone. The bounded branch path works on
    // at most 9 KiB and can omit the lookahead address calculations.
    for (usize j = test->insts.size(); j > 0; --j)
        if (is_prefetch(test->insts[j - 1])) test->erase_at(j - 1);
    for (Block* from : {join, latch}) {
        usize edge = pred_index(exit, from);
        exit->preds.push_back(map[from->id]);
        for (Inst* i : exit->phis()) add_operand(i, vm.get(i->ops[edge]));
    }
    pre->take_last();
    IRBuilder ib(f, pre);
    // Limit the number of descents using data-dependent branches even
    // for very large initial extents. Both strategies are exact.
    // Spend at most a quarter of L1D on the branch path. Keep the
    // predictor cap even on CPUs with very large private caches.
    int max_branch_nodes = cpu_tune.l1d ? min(2304, cpu_tune.l1d * 64) : 2304;
    if (cpu_tune.tree_nodes) max_branch_nodes = cpu_tune.tree_nodes;
    ib.end(ib.cmp(Op::Ugt, bound, ib.constant(Ty::I32, max_branch_nodes)), map[test->id], test);
    Block* take = f.new_block();
    both->take_last();
    IRBuilder(f, both).end(pick->ops[0], take, join);
    take->preds = {both};
    IRBuilder(f, take).branch(nullptr, join);
    set_operand(idx, k, left);
    add_operand(idx, right);
    set_operand(value, k, a);
    add_operand(value, b);
#endif
    // The latch already checked the next left index. Carry that value
    // and read the first child before testing for a second child.
    Inst* tail = latch->terminator()->ops[0];
    if (tail->op == Op::Ult && rhs(tail->ops[0], Op::Add, 1) && rhs(tail->ops[0]->ops[0], Op::Shl, 1) &&
        tail->ops[0]->ops[0]->ops[0] == idx && left->block == test && right->block == test &&
        a->ops[0]->ops[0]->block != test && !inside(a->ops[0]->ops[0]->block)) {
        Inst* first = nullptr;
        if (pre->preds.size() == 1 && pre->preds[0]->terminator()->op == Op::CondBr) {
            Inst* check = pre->preds[0]->terminator()->ops[0];
            if (check->op == Op::Ult && rhs(check->ops[0], Op::Add, 1) && rhs(check->ops[0]->ops[0], Op::Shl, 1) &&
                check->ops[0]->ops[0]->ops[0] == root->ops[0])
                first = check->ops[0];
        }
        bool adjacent = first && pre->preds[0]->succs[0] == pre;
        if (!first) {
            auto setup = IRBuilder(f).before_terminator(pre);
            auto start = setup.make(Op::Shl, Ty::I32, {root->ops[0], setup.constant(Ty::I32, 1)});
            first = setup.make(Op::Add, Ty::I32, {start, setup.constant(Ty::I32, 1)});
        }
        auto carry = [&](Block* header, Inst* next, Inst* firstIndex, Inst* second, Inst* firstLoad, Inst* singleLoad,
                         Inst* secondLoad) {
            Inst* child = IRBuilder(f).after_phis(header).make(Op::Phi, Ty::I32, {first, next});
            auto access = IRBuilder(f).before_terminator(header);
            Inst* ext = access.make(Op::ZExt, Ty::I64, {child});
            Inst* off = access.make(Op::Shl, Ty::I64, {ext, access.constant(Ty::I64, 2)});
            Inst* addr = access.make(Op::Add, Ty::I64, {a->ops[0]->ops[0], off});
            Inst* always = access.load(Ty::I32, Ty::I32, addr);
            always->set_align(1);
            set_operand(second, 0, child);
            set_operand(second, 1, IRBuilder(f).entry_const(Ty::I32, 1));
            // Both incoming edges proved the left index strictly below an
            // unsigned 32-bit bound. The right index cannot wrap. Keep its
            // load on the original edge, even with adjacent addressing.
            if (adjacent) {
                auto ir = IRBuilder(f).before(secondLoad);
#ifdef FTL_ARCH_A64
                // ARM64 scaled register addressing cannot also encode
                // a displacement. Bias the base before the descent.
                auto setup = IRBuilder(f).before_terminator(pre);
                Inst* neighbor = setup.offset(a->ops[0]->ops[0], 4);
                set_operand(secondLoad, 0, WordLoops::plus(ir, neighbor, off));
#else
                set_operand(secondLoad, 0, ir.offset(WordLoops::plus(ir, a->ops[0]->ops[0], off), 4));
#endif
            }
            Replacer repl(f);
            repl.set(firstIndex, child);
            repl.set(firstLoad, always);
            repl.set(singleLoad, always);
            repl.apply(f);
            return child;
        };
        Inst* one = value->ops[1 - k];
#ifdef FTL_ARCH_X64
        carry(map[test->id], vm.get(tail->ops[0]), vm.get(left), vm.get(right), vm.get(a), vm.get(one), vm.get(b));
#endif
        [[maybe_unused]] Inst* child = carry(test, tail->ops[0], left, right, a, one, b);
#ifdef FTL_ARCH_A64
        // Lay out the common two-child case as the fall-through.
        auto guard = IRBuilder(f).before_terminator(test);
        set_operand(test->terminator(), 0, guard.cmp(Op::Uge, right, bound));
        test->succs = {single, both};
        if ((a64_cortex_a76 || target_os_macos) && adjacent && pre->preds[0]->terminator()->ops[0]->ops[1] == bound &&
            tail->ops[1] == bound)
            paired_descent(f, pre, test, both, single, join, latch, exit, first, bound, child, pick);
#else
        // A missing second child and an unsuccessful comparison take
        // exactly the same path after lifting the left load.
        both->succs.replace(join, single);
        single->preds.push_back(both);
        remove_pred(join, both);
        // On the bounded path both entry and latch compare the left index
        // with the same bound. Entry proves bound > 0. A left index below
        // bound - 1 permits both loads, equality means one last child,
        // and a larger index exits without loading either child.
        if (adjacent && tail->ops[1] == bound && pre->preds[0]->terminator()->ops[0]->ops[1] == bound) {
            Block* setup = split_edge(f, pre, usize(1));
            Vec<Block*> copies(f.blocks.size(), nullptr);
            ValueMap selected(usize(f.next_id));
            clone_region(f, {test, both, single, take, join, latch}, copies, selected);
            Block *hot = copies[test->id], *back = copies[latch->id], *finish = f.new_block();
            setup->take_last();
            IRBuilder entry(f, setup);
            Inst* last = entry.make(Op::Add, Ty::I32, {bound, entry.constant(Ty::I32, -1)});
            entry.end(entry.cmp(Op::Ult, first, last), hot, test);
            hot->take_last();
            IRBuilder(f, hot).end(nullptr, copies[both->id]);
            remove_pred(copies[single->id], hot);
            Inst* next = selected.get(tail->ops[0]);
            back->take_last();
            IRBuilder loop(f, back);
            loop.end(loop.cmp(Op::Ult, next, last), hot, finish);
            finish->preds = {back};
            IRBuilder rest(f, finish);
            rest.end(rest.cmp(Op::Ne, next, last), exit, test);
            test->preds.push_back(finish);
            for (Inst* i : test->phis()) add_operand(i, selected.get(i->ops[1]));
            for (Block* from : {join, latch}) {
                usize pos = pred_index(exit, from);
                exit->preds.push_back(from == join ? copies[join->id] : finish);
                for (Inst* i : exit->phis()) add_operand(i, selected.get(i->ops[pos]));
            }
            // The only remaining entries to test have left == last.
            // There is no right child. If the left child wins, its own
            // left index is 2 * bound - 1, outside the heap without
            // wrapping because this path has 1 <= bound <= 2304.
            peeled_leaf = true;
            for (Block* b : {test, latch}) {
                Block* dead = b->succs[0];
                Block* live = b->succs[1];
                b->take_last();
                IRBuilder(f, b).end(nullptr, live);
                remove_pred(dead, b);
            }
        }
#endif
    }
    f.cfg_changed();
    compute_rpo(f);
    compute_dominators(f);
#ifdef FTL_ARCH_X64
    if (peeled_leaf) simplify_cfg(f);
#endif
    eliminate_dead_code(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "bounded tree");
    }
}

// If a diamond compares a[i] and a[j] and then reads a[chosen],
// carry the winning value alongside the index. The bypass edge might
// only have permission to read one element. Keep that load on its edge.
inline bool forward(Function& f, Inst* load) {
    if (load->op != Op::Load || load->mem != Ty::I32 || load->ty != Ty::I32) return false;
    Block* join = load->block;
    Inst* addr = load->ops[0];
    Inst* idx = WordLoops::index_of(addr);
    if (!idx || idx->op != Op::Phi || idx->block != join || join->preds.size() != 2 ||
        join->count_leading(Op::Phi) != 1)
        return false;
    usize k = idx->ops[0]->op == Op::Select ? 0 : 1;
    Inst *pick = idx->ops[k], *fallback = idx->ops[1 - k], *base = addr->ops[0];
    Block *both = join->preds[k], *test = join->preds[1 - k];
    if (pick->op != Op::Select || pick->block != both || both->preds.size() != 1 || both->preds[0] != test ||
        test == join || both == join || test->terminator()->op != Op::CondBr || both->terminator()->op != Op::Br ||
        base->block == join || base->block == both)
        return false;
    Inst* cmp = pick->ops[0];
    if (cmp->op != Op::Ult && cmp->op != Op::Slt) return false;
    Inst *a = cmp->ops[0], *b = cmp->ops[1];
    auto reads = [&](Inst* x, Inst* i) {
        return x->op == Op::Load && x->block == both && x->mem == Ty::I32 && x->ty == Ty::I32 &&
               WordLoops::index_of(x->ops[0]) == i && x->ops[0]->ops[0] == base;
    };
    if (pick->ops[2] != fallback || !reads(a, fallback) || !reads(b, pick->ops[1])) return false;
    for (Inst* i : both->insts)
        if (i != a && i != b && i != both->terminator() && !is_pure(i->op)) return false;
    for (Inst* i : join->insts) {
        if (i == load) break;
        if (i != idx && !is_pure(i->op)) return false;
    }

    Block* single = split_edge(f, test, test->succs[0] == join ? 0 : 1);
    IRBuilder ib = IRBuilder(f).before_terminator(single);
    Inst* off = ib.make(Op::Shl, Ty::I64, {ib.make(Op::ZExt, Ty::I64, {fallback}), ib.constant(Ty::I64, 2)});
    Inst* one = ib.load(Ty::I32, Ty::I32, ib.make(Op::Add, Ty::I64, {base, off}));
    one->set_align(1);
    Inst* winner = IRBuilder(f).before_terminator(both).make(Op::Select, Ty::I32, {cmp, b, a});
    Inst* value = IRBuilder(f).after_phis(join).make(Op::Phi, Ty::I32, {k ? one : winner, k ? winner : one});
    Replacer r(f);
    r.set(load, value);
    r.apply(f);
    compute_rpo(f);
    compute_dominators(f);
    tree(f, test, single, both, join, idx, value, pick, a, b, k);
    eliminate_dead_code(f);
    if (verify_enabled()) verify_dominance(f, "selected load");
    return true;
}

inline void lower(Function& f) {
    for (Inst* i : insts_of(f))
        if (forward(f, i)) return;
}
} // namespace Ftl::Backend::SelectedLoad
