// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::MCU {
using namespace IR;

// At cursor i, lanes i%4..3 in its word are zero unless i%4 == 0.
// The first lane always clears the word before use. A byte store followed
// by advancing one lane preserves the invariant, even when i wraps.
// Prove this simultaneously for all candidate stores, following phis
// backwards and rejecting every other intervening write.
struct AppendProof {
    struct Site { Inst *store, *index, *test, *clear; };
    Vec<Site> sites;
    Inst* base = nullptr;

    static bool transparent(Inst* i) {
        return is_pure(i->op) || i->op == Op::Load || i->op == Op::Phi ||
               i->op == Op::Br || i->op == Op::CondBr;
    }
    bool recognize(Inst* store) {
        using BitWindow::right;
        Block* join = store->block;
        Inst* addr = store->ops[0];
        if (addr->op != Op::Add || addr->ops[0]->op != Op::Arg || addr->ops[1]->op != Op::ZExt ||
            !right(addr->ops[1]->ops[0], Op::And, 0x1fffffff) || join->preds.size() != 2) return false;
        Inst* index = addr->ops[1]->ops[0]->ops[0];
        if (index->op != Op::Phi || index->ty != Ty::I32) return false;
        if (base && addr->ops[0] != base) return false;
        base = addr->ops[0];
        Block* head = join->preds[0];
        Block* zero = join->preds[1];
        if (head->terminator()->op != Op::CondBr || head->succs[0] != zero || head->succs[1] != join ||
            zero->preds.size() != 1 || zero->terminator()->op != Op::Br || zero->succs[0] != join) return false;
        Inst* test = head->terminator()->ops[0];
        if (test->block != head || !right(test, Op::Eq, 0) || !right(test->ops[0], Op::And, 31)) return false;
        Inst* bits = test->ops[0]->ops[0];
        if (!right(bits, Op::Shl, 3) || bits->ops[0] != index) return false;
        Inst* clear = nullptr;
        for (Inst* i : zero->insts) {
            if (transparent(i)) continue;
            if (i->op != Op::Store || i->mem != Ty::I32 || !i->ops[1]->is_const(0)) return false;
            Inst* a = i->ops[0];
            if (a->op != Op::Add || a->ops[0] != base || !right(a->ops[1], Op::Shl, 2)) return false;
            Inst* ext = a->ops[1]->ops[0];
            if (ext->op != Op::ZExt || !right(ext->ops[0], Op::Shr, 5) ||
                ext->ops[0]->ops[0] != bits) return false;
            if (clear) return false;
            clear = i;
        }
        if (!clear) return false;
        for (Inst* i : join->insts) {
            if (i == store) break;
            if (!transparent(i)) return false;
        }
        sites.push_back({store, index, test, clear});
        return true;
    }

    bool prove() {
        using State = Pair<Block*, Inst*>;
        Vec<State> work;
        for (auto s : sites) work.push_back({s.test->block, s.index});
        for (usize k = 0; k < work.size(); ++k) {
            if (work.size() > 256) return false;
            auto [b, cursor] = work[k];
            if (cursor->is_const(0)) continue;
            bool next = BitWindow::right(cursor, Op::Add, 1);
            Inst* phi = next ? cursor->ops[0] : cursor;
            if (phi->op != Op::Phi || b->preds.empty()) return false;
            bool matched = false;
            for (usize j = b->insts.size(); j; --j) {
                Inst* i = b->insts[j-1];
                if (transparent(i)) continue;
                if (next)
                    for (auto s : sites)
                        if (s.store == i && s.index == phi) matched = true;
                if (!matched) return false;
                break;
            }
            if (matched) continue;
            if (next && phi->block == b) return false;
            for (usize j = 0; j < b->preds.size(); ++j) {
                State prev{b->preds[j], phi->block == b ? phi->ops[j] : cursor};
                if (!contains(work, prev)) work.push_back(prev);
            }
        }
        return true;
    }
};

struct ForwardCopy {
    Block *pre, *exit;
    Inst *base, *index, *count, *distance, *advance;
    usize edge;
};

// Take four iterations together only on an aligned lane, after the
// existing clear. The first byte was loaded before the clear. Preserve
// the exact forward load/store order of the next three, even at distance
// one. Leave at least one scalar iteration to define every live-out.
inline bool batch_append(Function& f, AppendProof::Site s, Inst* base, ForwardCopy* copy) {
    using BitWindow::right;
    Inst* index = s.index;
    Block* head = s.test->block;
    Block* zero = head->succs[0];
    Block* join = s.store->block;
    if (index->block != head || head->count_leading(Op::Phi) != 2 || head->insts[0] != index ||
        head->preds.size() != 2 || join->terminator()->op != Op::Br || join->count_leading(Op::Phi)) return false;
    Block* latch = join->succs[0];
    if (latch->preds.size() != 1 || latch != head->preds[1] || latch->terminator()->op != Op::CondBr ||
        latch->succs[0] != head || latch->succs[1] == head || latch->count_leading(Op::Phi)) return false;
    Inst* count = head->insts[1];
    Inst* advance = index->ops[1];
    Inst* dec = count->ops[1];
    Inst* test = latch->terminator()->ops[0];
    if (count->ty != Ty::I32 || !right(advance, Op::Add, 1) || advance->ops[0] != index ||
        !right(dec, Op::Add, -1) || dec->ops[0] != count || !right(test, Op::Ne, 0) || test->ops[0] != dec)
        return false;
    Inst* load = s.store->ops[1];
    if (load->op != Op::Load || load->mem != Ty::I8 || load->block != head || load->mem_signed) return false;
    Inst* addr = load->ops[0];
    if (addr->op != Op::Add || addr->ops[0] != base || addr->ops[1]->op != Op::ZExt) return false;
    Inst* pos = addr->ops[1]->ops[0];
    if (pos->op != Op::Sub || pos->ty != Ty::I32 || pos->ops[0] != index) return false;
    Inst* distance = pos->ops[1];
    if (!distance->is_const() && (distance->block == head || !dominates(distance->block, head))) return false;
    for (Block* b : {head, zero, join, latch})
        for (Inst* i : b->insts) {
            if (i == s.store || i == load || (b == zero && i->op == Op::Store)) continue;
            if (i->op == Op::Load || !AppendProof::transparent(i)) return false;
        }
    if (copy) {
        // The extra version can bypass this loop only when the only
        // live-out defined inside it is the advanced cursor on exit.
        Block *pre = head->preds[0], *exit = latch->succs[1];
        if (pre->terminator()->op != Op::Br || !dominates(pre, head) ||
            !dominates(base->block, pre) ||
            (!distance->is_const() && !dominates(distance->block, pre))) return false;
        usize edge = 0;
        while (edge < exit->preds.size() && exit->preds[edge] != latch) ++edge;
        if (edge == exit->preds.size()) return false;
        auto internal = [&](Block* b) { return b == head || b == zero || b == join || b == latch; };
        for (Inst* i : insts_of(f))
            if (!internal(i->block))
                for (usize j = 0; j < i->ops.size(); ++j) {
                    Inst *v = i->ops[j];
                    if (!v->is_const() && internal(v->block) &&
                        !(i->block == exit && i->op == Op::Phi && j == edge && v == advance))
                        return false;
                }
        *copy = {pre, exit, base, index->ops[0], count->ops[0], distance, advance, edge};
        return true;
    }
    Block* batch = f.new_block();
    zero->take_last();
    IRBuilder guard(f, zero);
    guard.end(guard.cmp(Op::Ugt, count, guard.constant(Ty::I32, 4)), batch, join);
    batch->preds = {zero};
    IRBuilder ib(f, batch);
    // No intervening reads. A single aligned word store both writes
    // the first byte and clears the remaining three. On the short path
    // the original scalar store writes the same byte again.
    Inst* dst = s.store->ops[0];
    set_operand(s.clear, 1, load);
    for (int j = 1; j <= 3; ++j) {
        // The ILP32 address is computed modulo 2^32.
        Inst* byte = ib.load(Ty::I32, Ty::I8, ib.offset(addr, j));
        ib.store(Ty::I8, ib.offset(dst, j), byte);
    }
    Inst* next = ib.make(Op::Add, Ty::I32, {index, ib.constant(Ty::I32, 4)});
    Inst* left = ib.make(Op::Add, Ty::I32, {count, ib.constant(Ty::I32, -4)});
    ib.branch(nullptr, head);
    add_operand(index, next);
    add_operand(count, left);
    return true;
}

inline void lower_appends(Function& f, Vec<Inst*>& fused, bool batch, ForwardCopy* copy = nullptr) {
    if (fused.empty() || fused.size() > 8) return;
    AppendProof proof;
    for (Inst* st : fused)
        if (!proof.recognize(st)) return;
    if (!proof.prove()) return;
    for (auto s : proof.sites) {
        set_operand(s.store, 1, s.store->ops[1]->ops[1]);
        auto ib = IRBuilder(f).before(s.test);
        set_operand(s.test, 0, ib.make(Op::And, Ty::I32, {s.index, ib.constant(Ty::I32, 3)}));
        if (batch) {
            // On the zero edge i % 4 == 0, so the two addresses agree.
            Inst* masked = ib.make(Op::And, Ty::I32, {s.index, ib.constant(Ty::I32, 0x1fffffff)});
            Inst* offset = ib.make(Op::ZExt, Ty::I64, {masked});
            Inst* dst = ib.make(Op::Add, Ty::I64, {proof.base, offset});
            set_operand(s.clear, 0, dst);
            set_operand(s.store, 0, dst);
        }
    }
    fused.clear(); // Successful sites now use plain stores, not read-modify-write.
    eliminate_dead_code(f);
    if (batch)
        for (auto s : proof.sites)
            if (batch_append(f, s, proof.base, copy)) break;
}
} // namespace Ftl::Backend::MCU
