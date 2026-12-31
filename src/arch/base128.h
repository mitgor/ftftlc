// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::Base128 {
using namespace IR;
using WordLoops::rhs;

// Version a byte recurrence that resets its shift and value at every
// terminator. Keep the scalar path for short tails and long continuations.
struct Decoder {
    Block *head, *pre, *more, *emit, *exit;
    Inst *src, *dst, *n, *pos, *count, *value, *shift, *next_count;
    usize entry;

    bool local(Block* b) const { return b == head || b == more || b == emit; }
    bool match(Function& f, Block* h) {
        if (h->preds.size() != 3 || h->count_leading(Op::Phi) != 4 || h->terminator()->op != Op::CondBr) return false;
        head = h;
        more = h->succs[0];
        emit = h->succs[1];
        if (more == emit || more == h || emit == h) return false;
        for (Block* b : {more, emit}) {
            if (b->preds.size() != 1 || b->terminator()->op != Op::CondBr || b->succs[0] != h) return false;
        }
        exit = more->succs[1];
        if (emit->succs[1] != exit || local(exit) || exit->count_leading(Op::Phi) != 1) return false;
        for (Block* b : h->preds)
            if (!local(b)) pre = b;
        if (!pre || pre->terminator()->op != Op::Br) return false;
        entry = pred_index(h, pre);
        usize a = pred_index(h, more), b = pred_index(h, emit);
        for (Inst* i : h->phis()) {
            if (i->ty != Ty::I32 || !i->ops[entry]->is_const(0)) return false;
            Inst *m = i->ops[a], *e = i->ops[b];
            if (m == i && rhs(e, Op::Add, 1) && e->ops[0] == i)
                count = i, next_count = e;
            else if (e->is_const(0) && rhs(m, Op::Add, 7) && m->ops[0] == i)
                shift = i;
            else if (e->is_const(0) && m->op == Op::Or && m->ops[0] == i)
                value = i;
            else if (rhs(e, Op::Add, 1) && rhs(m, Op::Add, 1) && e->ops[0] == i && m->ops[0] == i)
                pos = i;
        }
        if (!count || !shift || !value || !pos) return false;
        for (Block* l : {more, emit}) {
            Inst* test = l->terminator()->ops[0];
            if (test->op != Op::Ult || test->ops[0] != pos->ops[l == more ? a : b] || (n && test->ops[1] != n))
                return false;
            n = test->ops[1];
        }
        Inst* part = value->ops[a]->ops[1];
        if (part->op != Op::Shl || part->ops[1] != shift || !rhs(part->ops[0], Op::And, 127)) return false;
        Inst* byte = part->ops[0]->ops[0];
        Inst* t = h->terminator()->ops[0];
        if (!rhs(t, Op::Ne, 0) || !rhs(t->ops[0], Op::And, 128) || t->ops[0]->ops[0] != byte || byte->op != Op::Load ||
            byte->block != h || byte->mem != Ty::I8 || byte->ty != Ty::I32 || byte->mem_signed)
            return false;
        Inst* addr = byte->ops[0];
        if (addr->op != Op::Add || addr->ops[1]->op != Op::ZExt || addr->ops[1]->ops[0] != pos) return false;
        src = addr->ops[0];
        for (Block* block : {head, more, emit})
            for (Inst* i : block->insts) {
                if (i->op == Op::Store) {
                    if (block != emit || dst || i->mem != Ty::I32 || WordLoops::index_of(i->ops[0]) != count ||
                        i->ops[1] != value->ops[a])
                        return false;
                    dst = i->ops[0]->ops[0];
                } else if (i != byte && i != block->terminator() && !(block == head && i->op == Op::Phi) &&
                           !is_pure(i->op))
                    return false;
            }
        if (!dst || local(src->block) || local(dst->block) || local(n->block)) return false;
        Inst* result = exit->insts.front();
        if (result->ops[pred_index(exit, more)] != count || result->ops[pred_index(exit, emit)] != next_count)
            return false;
        for (usize k = 0; k < exit->preds.size(); ++k)
            if (!local(exit->preds[k]) && local(result->ops[k]->block)) return false;
        for (Inst* i : insts_of(f))
            if (!local(i->block) && i != result)
                for (Inst* o : i->ops)
                    if (local(o->block)) return false;
        return true;
    }

    void lower(Function& f) {
        Block *loop = f.new_block(), *put = f.new_block(), *tail = f.new_block(), *fallback = f.new_block();
        Block* lanes[5] = {loop};
        for (int j = 1; j < 5; ++j)
            lanes[j] = f.new_block();
        pre->take_last();
        IRBuilder init(f, pre);
        Inst* zero = init.constant(Ty::I32, 0);
        // For n >= 5 the test i < n-4 leaves room for the entire chain.
        // Never speculate the next byte over a terminator or its store.
        Inst* limit = init.make(Op::Add, Ty::I32, {n, init.constant(Ty::I32, -4)});
        init.branch(init.cmp(Op::Ugt, n, init.constant(Ty::I32, 4)), loop, fallback);
        IRBuilder start(f, loop);
        Inst* i = start.make(Op::Phi, Ty::I32, {zero});
        Inst* c = start.make(Op::Phi, Ty::I32, {zero});
        Inst* ptr = start.make(Op::Add, Ty::I64, {src, start.make(Op::ZExt, Ty::I64, {i})});
        IRBuilder store(f, put);
        Inst* bits = store.make(Op::Phi, Ty::I32);
        Inst* next = store.make(Op::Phi, Ty::I32);
        Inst* acc = nullptr;
        for (int j = 0; j < 5; ++j) {
            IRBuilder ib(f, lanes[j]);
            Inst* x = ib.load(Ty::I32, Ty::I8, ib.offset(ptr, j));
            Inst* data = ib.make(Op::And, Ty::I32, {x, ib.constant(Ty::I32, 127)});
            if (j) {
                Inst* part = ib.make(Op::Shl, Ty::I32, {data, ib.constant(Ty::I32, 7 * j)});
                acc = ib.make(Op::Or, Ty::I32, {acc, part});
            } else
                acc = data;
            add_operand(bits, acc);
            add_operand(next, ib.make(Op::Add, Ty::I32, {i, ib.constant(Ty::I32, j + 1)}));
            Inst* high = ib.make(Op::And, Ty::I32, {x, ib.constant(Ty::I32, 128)});
            ib.branch(ib.cmp(Op::Ne, high, zero), j == 4 ? fallback : lanes[j + 1], put);
        }
        Inst* index = store.make(Op::ZExt, Ty::I64, {c});
        Inst* off = store.make(Op::Shl, Ty::I64, {index, store.constant(Ty::I64, 2)});
        store.store(Ty::I32, store.make(Op::Add, Ty::I64, {dst, off}), bits)->set_align(1);
        Inst* inc = store.make(Op::Add, Ty::I32, {c, store.constant(Ty::I32, 1)});
        store.branch(store.cmp(Op::Ult, next, limit), loop, tail);
        add_operand(i, next);
        add_operand(c, inc);
        IRBuilder rest(f, tail);
        rest.branch(rest.cmp(Op::Ult, next, n), fallback, exit);
        add_operand(exit->insts.front(), inc);
        // No state has been committed if all five continuation bits were
        // set. Restart that value with the original recurrence.
        IRBuilder slow(f, fallback);
        Inst* old_i = slow.make(Op::Phi, Ty::I32, {zero, i, next});
        Inst* old_c = slow.make(Op::Phi, Ty::I32, {zero, c, inc});
        slow.end(nullptr, head);
        head->preds.replace(pre, fallback);
        set_operand(pos, entry, old_i);
        set_operand(count, entry, old_c);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "base128");
        }
    }
};

inline void lower(Function& f) {
    for (Block* h : f.blocks) {
        Decoder d{};
        if (d.match(f, h)) {
            d.lower(f);
            return;
        }
    }
}
} // namespace Ftl::Backend::Base128
