// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/builder.h"

namespace Ftl::Backend::MCU {
using namespace IR;

inline bool aligned_words(const WordLoops::Plan& p) {
    for (Inst* i : p.memory)
        if (i->align() < 4) return false;
    return true;
}

// For a guarded comparison of two array elements, forward the loaded
// value along with the selected index. The bypass path also reads the
// default element, so it is safe to hoist that load above the guard.
// Do not speculate the second load, which may be beyond the array.
inline void forward_selected_words(Function& f) {
    using namespace WordLoops;
    auto word = [](Inst* i) { return i->op == Op::Load && i->ty == Ty::I32 && i->mem == Ty::I32; };
    const usize original = f.blocks.size();
    for (usize k = 0; k < original; ++k) {
        Block* join = f.blocks[k];
        if (join->preds.size() != 2 || join->count_leading(Op::Phi) != 1) continue;
        Block *test = join->preds[0], *choose = join->preds[1];
        if (test == join || choose == join || test == choose || choose->preds.size() != 1 || choose->preds[0] != test ||
            choose->terminator()->op != Op::Br || test->terminator()->op != Op::CondBr)
            continue;
        Inst *idx = join->insts[0], *left = idx->ops[0], *sel = idx->ops[1];
        if (idx->ty != Ty::I32 || sel->block != choose || sel->op != Op::Select || sel->ops[2] != left) continue;
        Inst *cmp = sel->ops[0], *right = sel->ops[1];
        if (cmp->op != Op::Ult || cmp->block != choose) continue;
        Inst *a = cmp->ops[0], *b = cmp->ops[1];
        if (!word(a) || !word(b) || a->block != choose || b->block != choose || index_of(a->ops[0]) != left ||
            index_of(b->ops[0]) != right)
            continue;
        Inst* base = a->ops[0]->ops[0];
        if (b->ops[0]->ops[0] != base || base->block == choose) continue;
        bool clean = true;
        for (Inst* i : choose->insts)
            if (i != a && i != b && i != choose->terminator() && !is_pure(i->op)) clean = false;
        Inst* reload = nullptr;
        for (Inst* i : join->insts) {
            if (i == idx) continue;
            if (word(i)) {
                if (index_of(i->ops[0]) == idx && i->ops[0]->ops[0] == base) reload = i;
                break;
            }
            if (!is_pure(i->op)) break;
        }
        if (!clean || !reload || a->align() < 4 || reload->align() < 4) continue;
        auto ib = IRBuilder(f).before_terminator(test);
        Inst* ext = ib.make(Op::ZExt, Ty::I64, {left});
        Inst* off = ib.make(Op::Shl, Ty::I64, {ext, ib.constant(Ty::I64, 2)});
        Inst* addr = ib.make(Op::Add, Ty::I64, {base, off});
        Inst* first = ib.load(Ty::I32, Ty::I32, addr);
        first->set_align(4);
        // ILP32 byte addresses wrap modulo 2^32 even for a wrapping index.
        if (left->op == Op::Add && right->op == Op::Add && left->ops[0] == right->ops[0] && left->ops[1]->is_const() &&
            right->ops[1]->is_const() && u32(right->ops[1]->imm) == u32(left->ops[1]->imm) + 1)
            set_operand(b, 0, IRBuilder(f).before(b).offset(addr, 4));
        // Both phis must use the same branch. Separate selects can
        // otherwise produce two comparisons on base RV32IMC.
        Block* fallback = f.new_block();
        test->succs.replace(join, fallback);
        fallback->preds = {test, choose};
        IRBuilder(f, fallback).end(nullptr, join);
        choose->take_last();
        IRBuilder(f, choose).end(cmp, join, fallback);
        join->preds.set(0, fallback);
        set_operand(idx, 1, right);
        Inst* paired = IRBuilder(f).after_phis(join).make(Op::Phi, Ty::I32, {first, b});
        Replacer repl(f);
        repl.set(a, first);
        repl.set(reload, paired);
        repl.apply(f);
    }
    if (f.blocks.size() != original) {
        eliminate_dead_code(f);
        compute_rpo(f);
        compute_dominators(f);
        compute_loop_depth(f);
    }
}
} // namespace Ftl::Backend::MCU
