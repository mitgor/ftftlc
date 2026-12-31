// MIT License, see LICENSE
#pragma once
namespace Ftl::Backend::IA32 {
using namespace IR;

inline bool fits_byte(Inst *value, Block *site) {
    if (value->ty != Ty::I32) return false;
    if (value->is_const()) return u32(value->imm) < 256;
    if (value->op == Op::Load && value->mem == Ty::I8 && !value->mem_signed) return true;
    if (BitWindow::right(value, Op::And, 255)) return true;
    // A prior unsigned bound may establish the same fact on this path.
    for (Block *child = site; child->idom && child->idom != child; child = child->idom) {
        Block *parent = child->idom;
        if (child->preds.size() != 1 || parent->terminator()->op != Op::CondBr || parent->succs[0] != child ||
            parent->succs[1] == child)
            continue;
        Inst *test = parent->terminator()->ops[0];
        if (BitWindow::right(test, Op::Ult, 256) && test->ops[0] == value) return true;
    }
    return false;
}

// Convert a packed read/OR/write into a byte OR. Preserve any preceding
// zero store, including the first word of each new group. The high three
// bits of the original byte index disappear when shifted left in i32.
inline void byte_or(Function &f, Vec<Inst *> &fused) {
    using BitWindow::right;
    Vec<Inst *> stores;
    for (Inst *i : insts_of(f))
        if (i->op == Op::Store && i->mem == Ty::I32 && i->ops[1]->op == Op::Or) stores.push_back(i);
    if (stores.empty()) return;
    compute_rpo(f);
    compute_dominators(f);
    bool changed = false;
    for (Inst *st : stores) {
        Inst *v = st->ops[1];
        Inst *rd = v->ops[0], *part = v->ops[1], *word;
        if (rd->block != st->block || part->op != Op::Shl || part->ty != Ty::I32 || !right(part->ops[1], Op::And, 31))
            continue;
        Inst *base = BitWindow::array(rd, word);
        if (!base || st->ops[0] != rd->ops[0] || !right(word, Op::Shr, 5)) continue;
        Inst *bits = word->ops[0];
        if (bits != part->ops[1]->ops[0] || !right(bits, Op::Shl, 3) || !fits_byte(part->ops[0], st->block)) continue;
        Block *b = st->block;
        bool clean = true;
        for (usize j = b->index_of(rd) + 1; j < b->index_of(st); ++j)
            if (!is_pure(b->insts[j]->op)) clean = false;
        if (!clean) continue;
        IRBuilder ib = IRBuilder(f).before(st);
        Inst *index = ib.make(Op::And, Ty::I32, {bits->ops[0], ib.constant(Ty::I32, 0x1fffffff)});
        Inst *off = ib.make(Op::ZExt, Ty::I64, {index});
        Inst *addr = ib.make(Op::Add, Ty::I64, {base, off});
        Inst *byte = ib.load(Ty::I32, Ty::I8, addr);
        byte->set_align(1);
        Inst *val = ib.make(Op::Or, Ty::I32, {byte, part->ops[0]});
        set_operand(st, 0, addr);
        set_operand(st, 1, val);
        st->mem = Ty::I8;
        st->tbaa = 0;
        st->set_align(1);
        fused.push_back(st);
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
}
} // namespace Ftl::Backend::IA32
