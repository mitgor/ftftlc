// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::Packed64 {
using namespace IR;

// Match equivalent terminal bit stores after inlining. The clear,
// accumulation, carry and returned cursor must refer to the same fields.
struct Field {
    Block* head;
    Inst *base, *pos, *width, *value;

    static Inst* store(Block* b, Inst* read = nullptr) {
        Inst* st = nullptr;
        for (Inst* i : b->insts) {
            if (i == read || i == b->terminator() || is_pure(i->op)) continue;
            if (st || i->op != Op::Store || i->mem != Ty::I32) return nullptr;
            st = i;
        }
        return st;
    }
    static bool at(Inst* st, Inst* base, Inst* word) {
        Inst* a = st->ops[0];
        if (a->op != Op::Add || a->ops[0] != base || !BitWindow::right(a->ops[1], Op::Shl, 2)) return false;
        Inst* z = a->ops[1]->ops[0];
        return z->op == Op::ZExt && z->ops[0] == word;
    }
    bool match(Block* h) {
        using BitWindow::right;
        head = h;
        if (h->terminator()->op != Op::CondBr) return false;
        Inst* test = h->terminator()->ops[0];
        if (!right(test, Op::Eq, 0) || !right(test->ops[0], Op::And, 31)) return false;
        Inst* lane = test->ops[0];
        pos = lane->ops[0];
        if (pos->op != Op::Arg || pos->ty != Ty::I32) return false;
        Block *clear = h->succs[0], *put = h->succs[1];
        if (clear->preds.size() != 1 || clear->terminator()->op != Op::Br || clear->succs[0] != put ||
            put->preds.size() != 2 || put->terminator()->op != Op::CondBr)
            return false;
        Block *spill = put->succs[0], *exit = put->succs[1];
        if (spill->preds.size() != 1 || spill->terminator()->op != Op::Br || spill->succs[0] != exit ||
            exit->preds.size() != 2 || exit->terminator()->op != Op::Ret || exit->terminator()->ops.size() != 1)
            return false;
        Inst* next = exit->terminator()->ops[0];
        if (next->op != Op::Add || next->ops[0] != pos || !next->ops[1]->is_const()) return false;
        width = next->ops[1];
        if (width->imm < 1 || width->imm > 32) return false;
        Inst* carry = put->terminator()->ops[0];
        if (!right(carry, Op::Ugt, 32) || !right(carry->ops[0], Op::Add, width->imm) || carry->ops[0]->ops[0] != lane)
            return false;
        Inst* rd = nullptr;
        for (Inst* i : put->insts)
            if (i->op == Op::Load) rd = i;
        if (!rd) return false;
        Inst* word;
        base = BitWindow::array(rd, word);
        if (!base || base->op != Op::Arg || !right(word, Op::Shr, 5) || word->ops[0] != pos) return false;
        Inst *zero = store(clear), *write = store(put, rd), *high = store(spill);
        if (!zero || !write || !high || !at(zero, base, word) || !zero->ops[1]->is_const(0) ||
            write->ops[0] != rd->ops[0])
            return false;
        Inst* update = write->ops[1];
        if (update->op != Op::Or || update->ops[0] != rd || update->ops[1]->op != Op::Shl ||
            update->ops[1]->ops[1] != lane)
            return false;
        value = update->ops[1]->ops[0];
        if (value->block != h || value->ty != Ty::I32) return false;
        Inst* tail = high->ops[1];
        if (tail->op != Op::Shr || tail->ops[0] != value || tail->ops[1]->op != Op::Sub ||
            !tail->ops[1]->ops[0]->is_const(32) || tail->ops[1]->ops[1] != lane)
            return false;
        Inst* after = nullptr;
        for (Inst* i : spill->insts)
            if (right(i, Op::Add, 1) && i->ops[0] == word) after = i;
        if (!after || !at(high, base, after)) return false;
        for (Inst* i : exit->insts)
            if (i != exit->terminator() && !is_pure(i->op)) return false;
        return true;
    }
};

inline void merge_fields(Function& f) {
    Vec<Field> arms;
    for (Block* b : f.blocks) {
        Field field{};
        if (!field.match(b)) continue;
        if (!arms.empty() && (arms[0].base != field.base || arms[0].pos != field.pos)) continue;
        arms.push_back(field);
    }
    if (arms.size() < 3) return;
    Block *root = f.new_block(), *first = f.new_block(), *put = f.new_block();
    Block *extra = f.new_block(), *done = f.new_block();
    IRBuilder ib(f, root);
    Inst* value = ib.make(Op::Phi, Ty::I32);
    Inst* width = ib.make(Op::Phi, Ty::I32);
    for (Field a : arms) {
        a.head->take_last();
        IRBuilder arm(f, a.head);
        add_operand(value, a.value);
        add_operand(width, arm.constant(Ty::I32, a.width->imm));
        arm.branch(nullptr, root);
    }
    Inst *pos = arms[0].pos, *base = arms[0].base;
    Inst* count = ib.constant(Ty::I32, 32);
    Inst* lane = ib.make(Op::And, Ty::I32, {pos, ib.constant(Ty::I32, 31)});
    Inst* word = ib.make(Op::Shr, Ty::I32, {pos, ib.constant(Ty::I32, 5)});
    Inst* offset = ib.make(Op::Shl, Ty::I64, {ib.make(Op::ZExt, Ty::I64, {word}), ib.constant(Ty::I64, 2)});
    Inst* addr = ib.make(Op::Add, Ty::I64, {base, offset});
    ib.branch(ib.cmp(Op::Eq, lane, ib.constant(Ty::I32, 0)), first, put);
    IRBuilder initial(f, first);
    initial.store(Ty::I32, addr, value)->set_align(1);
    initial.branch(nullptr, done);
    IRBuilder body(f, put);
    Inst* old = body.load(Ty::I32, Ty::I32, addr);
    old->set_align(1);
    Inst* bits = body.make(Op::Shl, Ty::I32, {value, lane});
    body.store(Ty::I32, addr, body.make(Op::Or, Ty::I32, {old, bits}))->set_align(1);
    Inst* room = body.make(Op::Sub, Ty::I32, {count, lane});
    body.branch(body.cmp(Op::Ugt, width, room), extra, done);
    IRBuilder high(f, extra);
    Inst* carry = high.make(Op::Shr, Ty::I32, {value, room});
    high.store(Ty::I32, high.offset(addr, 4), carry)->set_align(1);
    high.branch(nullptr, done);
    IRBuilder last(f, done);
    last.make(Op::Ret, Ty::None, {last.make(Op::Add, Ty::I32, {pos, width})});
    remove_unreachable(f);
    eliminate_dead_code(f);
    compute_rpo(f);
    compute_dominators(f);
}
} // namespace Ftl::Backend::Packed64
