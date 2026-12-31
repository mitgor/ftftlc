// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::SelectedLoad {
using namespace IR;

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
    eliminate_dead_code(f);
    if (verify_enabled()) verify_dominance(f, "selected load");
    return true;
}

inline void lower(Function& f) {
    for (Inst* i : insts_of(f))
        if (forward(f, i)) return;
}
} // namespace Ftl::Backend::SelectedLoad
