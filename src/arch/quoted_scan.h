// MIT License, see LICENSE
#pragma once
#include "arch/rgba.h"
#include "ir/x86_vops.h"

namespace Ftl::Backend::QuotedScan {
using namespace IR;
using WordLoops::rhs;

// Recognize the byte DFA after fold_byte_classes. Require its exact state
// transitions and a private immutable membership table. Punctuation, quote
// and escape bytes are all properties of the input IR.
struct Scan {
    Block *pre, *head, *exit;
    Inst *pos, *count, *quoted, *escape, *src, *dst, *n;
    int quote, slash;
    Vec<int> members;
    usize entry;

    bool match(Function& f, Block* h) {
        if (h->preds.size() != 2 || h->count_leading(Op::Phi) != 4 || h->terminator()->op != Op::CondBr) return false;
        head = h;
        auto arm = [](Block* b, Op term) { return b->preds.size() == 1 && b->terminator()->op == term; };
        Block *skip = h->succs[0], *check = h->succs[1];
        if (!arm(skip, Op::Br) || !arm(check, Op::CondBr)) return false;
        Block *flip = check->succs[0], *state = check->succs[1];
        if (!arm(flip, Op::Br) || !arm(state, Op::CondBr)) return false;
        Block *inside = state->succs[0], *lookup = state->succs[1];
        if (!arm(inside, Op::Br) || !arm(lookup, Op::CondBr)) return false;
        Block *put = lookup->succs[0], *latch = lookup->succs[1];
        if (!arm(put, Op::Br) || latch->preds.size() != 5 || latch->terminator()->op != Op::CondBr ||
            latch->succs[0] != h || latch->count_leading(Op::Phi) != 3)
            return false;
        for (Block* b : {skip, flip, inside, put})
            if (b->succs[0] != latch) return false;
        exit = latch->succs[1];
        if (exit == h || exit->count_leading(Op::Phi) != 1) return false;
        entry = 1 - pred_index(h, latch);
        pre = h->preds[entry];
        if (pre->terminator()->op != Op::Br) return false;
        Inst *end = latch->terminator()->ops[0], *esc = h->terminator()->ops[0], *q = check->terminator()->ops[0],
             *st = state->terminator()->ops[0], *cls = lookup->terminator()->ops[0];
        if (!rhs(esc, Op::Ne, 0) || !rhs(st, Op::Ne, 0) || q->op != Op::Eq || !q->ops[1]->is_const() ||
            !rhs(cls, Op::Ne, 0) || end->op != Op::Ult || !rhs(end->ops[0], Op::Add, 1))
            return false;
        pos = end->ops[0]->ops[0];
        n = end->ops[1];
        quoted = st->ops[0];
        escape = esc->ops[0];
        Inst *byte = q->ops[0], *member = cls->ops[0];
        for (Inst* v : {byte, member})
            if (v->op != Op::Load || v->ty != Ty::I32 || v->mem != Ty::I8 || v->mem_signed ||
                v->ops[0]->op != Op::Add || v->ops[0]->ops[1]->op != Op::ZExt)
                return false;
        if (byte->block != h || byte->ops[0]->ops[1]->ops[0] != pos || member->block != lookup ||
            member->ops[0]->ops[1]->ops[0] != byte)
            return false;
        src = byte->ops[0]->ops[0];
        Inst* table = member->ops[0]->ops[0];
        if (table->op != Op::GlobalAddr || table->imm >= 0 || usize(-1 - table->imm) >= f.local_consts.size())
            return false;
        auto& bytes = f.local_consts[-1 - table->imm];
        if (bytes.size() != 256) return false;
        Inst* store = nullptr;
        Block* region[] = {h, skip, check, flip, state, inside, lookup, put, latch};
        auto local = [&](Block* b) {
            for (Block* x : region)
                if (x == b) return true;
            return false;
        };
        if (local(pre) || local(exit) || local(src->block) || local(n->block)) return false;
        for (Block* b : region)
            for (Inst* i : b->insts) {
                if (i->op == Op::Store) {
                    if (store || b != put || i->mem != Ty::I32 || i->ops[1] != pos) return false;
                    store = i;
                } else if (i != member && i != byte && i != b->terminator() && i->op != Op::Phi && !is_pure(i->op))
                    return false;
            }
        if (!store || !(count = WordLoops::index_of(store->ops[0]))) return false;
        dst = store->ops[0]->ops[0];
        if (local(dst->block)) return false;
        for (Inst* x : {pos, count, quoted, escape})
            if (x->block != h || x->op != Op::Phi || x->ty != Ty::I32 || !x->ops[entry]->is_const(0)) return false;
        if (pos->ops[1 - entry] != end->ops[0]) return false;
        auto incoming = [&](Inst* x, Block* b) { return x->ops[1 - entry]->ops[pred_index(latch, b)]; };
        for (Inst* x : {count, quoted, escape})
            if (x->ops[1 - entry]->op != Op::Phi || x->ops[1 - entry]->block != latch) return false;
        for (Block* b : latch->preds) {
            Inst *a = incoming(count, b), *v = incoming(quoted, b), *e = incoming(escape, b);
            if (b == put ? !rhs(a, Op::Add, 1) || a->ops[0] != count : a != count) return false;
            if (b == flip ? !rhs(v, Op::Xor, 1) || v->ops[0] != quoted : v != quoted) return false;
            if (b == inside) {
                if (e->op != Op::Eq || e->ops[0] != byte || !e->ops[1]->is_const()) return false;
                slash = int(e->ops[1]->imm);
            } else if (b == skip ? !e->is_const(0) : e != escape)
                return false;
        }
        quote = int(q->ops[1]->imm);
        if (quote == slash || u32(quote) > 255 || u32(slash) > 255) return false;
        for (int j = 0; j < 256; ++j)
            if (bytes[j] && j != quote) members.push_back(j);
        if (members.empty() || members.size() > 8) return false;
        Inst* result = exit->insts.front();
        if (result->ops[pred_index(exit, latch)] != count->ops[1 - entry]) return false;
        for (usize k = 0; k < exit->preds.size(); ++k)
            if (exit->preds[k] != latch && local(result->ops[k]->block)) return false;
        for (Inst* i : insts_of(f))
            if (!local(i->block) && i != result)
                for (Inst* x : i->ops)
                    if (local(x->block)) return false;
        return true;
    }

    void lower(Function& f) {
        Block *wide = f.new_block(), *emit = f.new_block(), *drain = f.new_block(), *step = f.new_block(),
              *tail = f.new_block(), *slow = f.new_block();
        pre->take_last();
        IRBuilder init(f, pre);
        Inst *zero = init.constant(Ty::I32, 0), *one = init.constant(Ty::I32, 1);
        Inst* len = init.make(Op::ZExt, Ty::I64, {n});
        Inst* safe = WordLoops::separate(init, src, len, dst, WordLoops::bytes(init, n));
        Inst* limit = init.make(Op::And, Ty::I32, {n, init.constant(Ty::I32, -32)});
        init.branch(init.make(Op::And, Ty::I32, {safe, init.cmp(Op::Ne, limit, zero)}), wide, slow);
        IRBuilder ib(f, wide);
        auto phi = [&]() { return ib.make(Op::Phi, Ty::I32, {zero}); };
        Inst *i = phi(), *c = phi(), *q = phi(), *e = phi();
        auto op = [&](Op code, Inst* x, Inst* y) { return ib.make(code, x->ty, {x, y}); };
        auto k = [&](i64 x) { return ib.constant(Ty::I32, x); };
        auto inv = [&](Inst* x) { return op(Op::Xor, x, k(-1)); };
        auto ext = [&](Inst* x) { return ib.make(Op::ZExt, Ty::I64, {x}); };
#ifdef FTL_ARCH_A64
        // Pair two NEON comparisons into one 32-bit mask. Each group
        // of eight lanes contributes distinct bits, so ADDP cannot carry
        // across byte boundaries. Keep the constants outside the loop.
        auto setup = IRBuilder(f).before_terminator(pre);
        Inst* weights = setup.make(Op::Splat, Ty::V128, {setup.constant(Ty::I64, i64(0x8040201008040201ULL))});
        weights->mem = Ty::I64;
        Inst* addr = op(Op::Add, src, ext(i));
        Inst* chunks[] = {ib.load(Ty::V128, Ty::V128, addr), ib.load(Ty::V128, Ty::V128, ib.offset(addr, 16))};
        for (auto v : chunks) v->set_align(1);
        auto pair = [&](Inst* x, Inst* y) {
            Inst* v = ib.make(Op::VOp, Ty::V128, {x, y});
            v->imm = neon_vop(false, 0, 23); // ADDP.16B
            return v;
        };
        auto bits = [&](int ch) {
            Inst* masks[2] = {};
            auto include = [&](int byte) {
                Inst* bytes = WordLoops::splat(setup, setup.constant(Ty::I32, i32(u32(byte) * 0x01010101u)));
                for (int j = 0; j < 2; ++j) {
                    Inst* match = ib.make(Op::VOp, Ty::V128, {chunks[j], bytes});
                    match->imm = neon_vop(true, 0, neon_eq);
                    if (masks[j]) {
                        match = op(Op::Or, masks[j], match);
                        match->mem = Ty::I32;
                    }
                    masks[j] = match;
                }
            };
            if (ch >= 0)
                include(ch);
            else
                for (int byte : members) include(byte);
            for (auto& mask : masks) {
                mask = op(Op::And, mask, weights);
                mask->mem = Ty::I32;
            }
            Inst* sums = pair(masks[0], masks[1]);
            sums = pair(sums, sums);
            Inst* result = ib.make(Op::VToInt, Ty::I32, {pair(sums, sums)});
            result->imm = i64(VToIntKind::Low32);
            return result;
        };
        Inst* matches = bits(-1);
        Inst* quotes = bits(quote);
        Inst* runs = op(Op::And, bits(slash), inv(e));
#else
        Inst* chunk = ib.load(Ty::V256, Ty::V256, op(Op::Add, src, ext(i)));
        chunk->set_align(1);
        auto eq = [&](int ch) {
            Inst* v = ib.make(Op::Splat, Ty::V256, {k(i32(u32(ch) * 0x01010101u))});
            v->mem = Ty::I32;
            Inst* mask = ib.make(Op::VOp, Ty::V256, {chunk, v});
            mask->imm = 0x74 | vop_l256 | vop_d256 | vop_x256 | vop_y256;
            return mask;
        };
        auto bits = [&](Inst* x) {
            Inst* m = ib.make(Op::VToInt, Ty::I32, {x});
            m->imm = i64(VToIntKind::MoveMaskB);
            return m;
        };
        Inst* mask = nullptr;
        for (int ch : members) {
            Inst* hit = eq(ch);
            if (mask) {
                mask = op(Op::Or, mask, hit);
                mask->mem = Ty::I32;
            } else
                mask = hit;
        }
        Inst* matches = bits(mask);
        Inst* quotes = bits(eq(quote));
        Inst* runs = op(Op::And, bits(eq(slash)), inv(e));
#endif
        // Add one at the start of each escape run. Carry reaches the
        // following byte. Opposite start/end parity identifies odd runs.
        Inst* starts = op(Op::And, runs, inv(op(Op::Shl, runs, one)));
        auto ends = [&](u32 parity) {
            Inst* carry = op(Op::Add, ext(runs), ext(op(Op::And, starts, k(parity))));
            return op(Op::And, carry, ib.constant(Ty::I64, parity == 0x55555555u ? 0xaaaaaaaaLL : 0x155555555LL));
        };
        Inst* after = op(Op::Or, ends(0x55555555u), ends(0xaaaaaaaau));
        Inst* escaped = op(Op::Or, e, op(Op::And, ib.make(Op::Trunc, Ty::I32, {after}), inv(runs)));
        Inst* in = op(Op::And, quotes, inv(escaped));
        for (int shift : {1, 2, 4, 8, 16}) in = op(Op::Xor, in, op(Op::Shl, in, k(shift)));
        in = op(Op::Xor, in, op(Op::Sub, zero, q));
        Inst* outside = inv(in);
        Inst* valid = op(Op::And, matches, outside);
        Inst* nextq = op(Op::Shr, in, k(31));
        Inst* nexte = op(Op::And, nextq, ib.make(Op::Trunc, Ty::I32, {op(Op::Shr, after, ib.constant(Ty::I64, 32))}));
        // An escape before a quote outside a string has no special
        // meaning. Replay from this chunk before committing any output.
        Inst* ambiguous = op(Op::And, op(Op::And, quotes, escaped), outside);
        ib.branch(ib.cmp(Op::Ne, ambiguous, zero), slow, emit);
        IRBuilder test(f, emit);
        test.branch(test.cmp(Op::Ne, valid, zero), drain, step);
        IRBuilder d(f, drain);
        Inst *todo = d.make(Op::Phi, Ty::I32, {valid}), *out = d.make(Op::Phi, Ty::I32, {c});
        Inst* index = d.make(Op::Add, Ty::I32, {i, d.make(Op::Ctz, Ty::I32, {todo})});
        d.store(Ty::I32, WordLoops::plus(d, dst, WordLoops::bytes(d, out)), index)->set_align(1);
        Inst* left = d.make(Op::And, Ty::I32, {todo, d.make(Op::Sub, Ty::I32, {todo, one})});
        Inst* inc = d.make(Op::Add, Ty::I32, {out, one});
        d.branch(d.cmp(Op::Ne, left, zero), drain, step);
        add_operand(todo, left);
        add_operand(out, inc);
        IRBuilder bump(f, step);
        Inst* result = bump.make(Op::Phi, Ty::I32, {c, inc});
        Inst* next = bump.make(Op::Add, Ty::I32, {i, bump.constant(Ty::I32, 32)});
        bump.branch(bump.cmp(Op::Ult, next, limit), wide, tail);
        add_operand(i, next);
        add_operand(c, result);
        add_operand(q, nextq);
        add_operand(e, nexte);
        IRBuilder rest(f, tail);
        rest.branch(rest.cmp(Op::Ult, next, n), slow, exit);
        add_operand(exit->insts.front(), result);
        IRBuilder scalar(f, slow);
        auto resume = [&](Inst* var, Inst* old, Inst* end) {
            set_operand(var, entry, scalar.make(Op::Phi, Ty::I32, {zero, old, end}));
        };
        resume(pos, i, next);
        resume(count, c, result);
        resume(quoted, q, nextq);
        resume(escape, e, nexte);
        scalar.end(nullptr, head);
        head->preds.replace(pre, slow);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "quoted scan");
        }
    }
};

inline void lower(Function& f) {
    for (Block* b : f.blocks) {
        Scan scan{};
        if (scan.match(f, b)) {
            scan.lower(f);
            return;
        }
    }
}
} // namespace Ftl::Backend::QuotedScan
