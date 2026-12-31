// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::ByteFields {
using namespace IR;
using WordLoops::rhs;

// Recognize a byte stream with two backedges. One consumes a byte,
// the other writes one accumulated word and resets the decoder.
struct Stream {
    enum class Kind { Base128, Radix };
    Block *head, *pre, *more, *emit, *exit;
    Inst *src, *dst, *n, *pos, *count, *value, *shift, *next_count;
    usize entry;
    i32 delimiter, radix, bias;

    bool local(Block* b) const { return b == head || b == more || b == emit; }
    bool match(Function& f, Block* h, Kind kind) {
        bool fixed = kind == Kind::Radix;
        if (h->preds.size() != 3 || h->count_leading(Op::Phi) != (fixed ? 3 : 4) || h->terminator()->op != Op::CondBr)
            return false;
        head = h;
        more = h->succs[fixed ? 1 : 0];
        emit = h->succs[fixed ? 0 : 1];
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
            else if (!fixed && e->is_const(0) && rhs(m, Op::Add, 7) && m->ops[0] == i)
                shift = i;
            else if (e->is_const(0) && (fixed ? m->op == Op::Add : m->op == Op::Or && m->ops[0] == i))
                value = i;
            else if (rhs(e, Op::Add, 1) && rhs(m, Op::Add, 1) && e->ops[0] == i && m->ops[0] == i)
                pos = i;
        }
        if (!count || (!fixed && !shift) || !value || !pos) return false;
        for (Block* l : {more, emit}) {
            Inst* test = l->terminator()->ops[0];
            if (test->op != Op::Ult || test->ops[0] != pos->ops[l == more ? a : b] || (n && test->ops[1] != n))
                return false;
            n = test->ops[1];
        }
        Inst* byte;
        Inst* t = h->terminator()->ops[0];
        if (fixed) {
            if (t->op != Op::Eq || !t->ops[1]->is_const() || u32(t->ops[1]->imm) > 255) return false;
            byte = t->ops[0];
            delimiter = i32(t->ops[1]->imm);
            Inst* v = value->ops[a];
            if (!v->ops[1]->is_const()) return false;
            bias = i32(v->ops[1]->imm);
            Inst* sum = v->ops[0];
            if (sum->op != Op::Add || sum->ops[1] != byte) return false;
            Inst* product = sum->ops[0];
            if (product->op != Op::Mul || product->ops[0] != value || !product->ops[1]->is_const()) return false;
            radix = i32(product->ops[1]->imm);
            if (radix < 2 || radix > 36) return false;
        } else {
            Inst* part = value->ops[a]->ops[1];
            if (part->op != Op::Shl || part->ops[1] != shift || !rhs(part->ops[0], Op::And, 127)) return false;
            byte = part->ops[0]->ops[0];
            if (!rhs(t, Op::Ne, 0) || !rhs(t->ops[0], Op::And, 128) || t->ops[0]->ops[0] != byte) return false;
        }
        if (byte->op != Op::Load || byte->block != h || byte->mem != Ty::I8 || byte->ty != Ty::I32 || byte->mem_signed)
            return false;
        Inst* addr = byte->ops[0];
        if (addr->op != Op::Add || addr->ops[1]->op != Op::ZExt || addr->ops[1]->ops[0] != pos) return false;
        src = addr->ops[0];
        for (Block* block : {head, more, emit})
            for (Inst* i : block->insts) {
                if (i->op == Op::Store) {
                    if (block != emit || dst || i->mem != Ty::I32 || WordLoops::index_of(i->ops[0]) != count ||
                        i->ops[1] != (fixed ? value : value->ops[a]))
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
};
} // namespace Ftl::Backend::ByteFields
