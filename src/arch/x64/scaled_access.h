// MIT License, see LICENSE
#pragma once
#include "ir/passes.h"
#include "arch/word_loops.h"

namespace Ftl::Backend::ScaledAccess {
using namespace IR;
using WordLoops::rhs;

// Prove that scaling a selected 32-bit subscript by two cannot wrap.
inline bool narrow(Inst* i) {
    if (i->ty != Ty::I32) return false;
    if (i->op == Op::Shr && i->ops[1]->is_const() && i->ops[1]->imm > 0 && i->ops[1]->imm < 32) return true;
    return i->op == Op::And && i->ops[1]->is_const() && i->ops[1]->imm >= 0;
}

// Replicated probe sites compete for L1I. Preserve the established
// 32-site layout unless a small cache or a measured profile says otherwise.
inline int probe_count() {
    if (cpu_tune.probe_group) return cpu_tune.probe_group;
    return cpu_tune.l1i && cpu_tune.l1i < 32 ? 16 : 32;
}
constexpr int key_batch = 4;


// Recognize the address of either word in a pair of 32-bit entries.
inline bool field(Inst* load, Inst* base, Inst* slot, bool payload) {
    if (load->op != Op::Load || load->ty != Ty::I32 || load->mem != Ty::I32) return false;
    Inst* addr = load->ops[0];
    if (payload) {
        if (!rhs(addr, Op::Add, 4)) return false;
        addr = addr->ops[0];
    }
    if (addr->op != Op::Add || addr->ops[0] != base || !rhs(addr->ops[1], Op::Shl, 3)) return false;
    Inst* ext = addr->ops[1]->ops[0];
    return ext->op == Op::ZExt && ext->ops[0] == slot;
}

// All uses of the selected index must disappear with the old payload
// address. Otherwise it would still need a phi input for each new retry.
inline bool private_index(Function& f, Inst* payload, Inst* index) {
    Inst* addr = payload->ops[0];
    Inst* base = addr->ops[0];
    Inst* scale = base->ops[1];
    return uses_in(f, addr) == 1 && uses_in(f, base) == 1 && uses_in(f, scale) == 1 &&
           uses_in(f, scale->ops[0]) == 1 && uses_in(f, index) == 1;
}

inline Inst* load_pair(Function& f, Inst* key) {
    Inst* pair = IRBuilder(f).before(key).load(Ty::I64, Ty::I64, key->ops[0]);
    pair->set_align(8);
    key->mem = Ty::None;
    set_form(key, Op::Trunc, {pair});
    return pair;
}

// Only group a closed, zero-based query loop with no other carried
// state. Keep a compact copy for short counts, unsigned wrap and tails.
inline bool group_queries(Function& f, Block* head, Block* match, Block* entry,
                          Block* retry, Block* test, Block* end, Inst* key, Inst*& write, Inst*& offset,
                          Inst* word, Inst*& selected, Inst*& pair) {
    if (key->op != Op::Load || key->ty != Ty::I32 || key->mem != Ty::I32 ||
        key->block != head || head->preds.size() != 2 || head->preds[1] != end ||
        head->count_leading(Op::Phi) != 1 || end->preds.size() != 4 ||
        end->terminator()->op != Op::CondBr || end->succs[0] != head)
        return false;
    Inst* pos = WordLoops::index_of(key->ops[0]);
    if (!pos || pos->op != Op::Add || !pos->ops[1]->is_const()) return false;
    Inst* iv = pos->ops[0];
    if (iv->ty != Ty::I32 || iv->op != Op::Phi || iv->block != head || !iv->ops[0]->is_const(0) ||
        !rhs(iv->ops[1], Op::Add, 1) || iv->ops[1]->ops[0] != iv || iv->ops[1]->block != end)
        return false;
    Inst* cmp = end->terminator()->ops[0];
    if (cmp->block != end || cmp->op != Op::Ult || cmp->ops[0] != iv->ops[1]) return false;
    Inst* count = cmp->ops[1];
    Block* pre = head->preds[0];
    if (count->op != Op::Arg || !entry_decides(pre, true, [&](const Inst* g, bool taken) {
            return taken && g->op == Op::Ugt && g->ops[1]->is_const(0) && g->ops[0] == count ? 1 : -1;
        })) return false;
    Inst* store = nullptr;
    for (Inst* i : end->insts)
        if (i->op == Op::Store && i->mem == Ty::I32 && WordLoops::index_of(i->ops[0]) == iv) store = i;
    if (!store || store->ops[0]->ops[0]->op != Op::Arg || uses_in(f, iv) != 3 || uses_in(f, iv->ops[1]) != 2)
        return false;
    Inst* addr = store->ops[0];
    if (uses_in(f, addr) != 1 || uses_in(f, addr->ops[1]) != 1 || uses_in(f, addr->ops[1]->ops[0]) != 1 ||
        uses_in(f, pos) != 1 || uses_in(f, cmp) != 1)
        return false;
    Block* exit = end->succs[1];
    Inst* input = key->ops[0]->ops[0];
    u32 bias = u32(pos->ops[1]->imm);
    if (!bias || input->op != Op::Arg || pre->succs.size() != 1 || exit->count_leading(Op::Phi)) return false;
    Vec<Block*> body = {head, match, entry, retry, test, end};
    auto inside = [&](Block* b) {
        return b == head || b == match || b == entry || b == retry || b == test || b == end;
    };
    if (inside(pre) || inside(exit)) return false;
    for (Block* b : body) {
        if (b->in_handler || b->insts.size() > 32) return false;
        for (Inst* i : b->insts)
            if (i != b->terminator() && i->op != Op::Phi && i->op != Op::Load && i != store && !is_pure(i->op))
                return false;
    }
    for (Inst* i : insts_of(f))
        if (!inside(i->block))
            for (Inst* op : i->ops)
                if (inside(op->block)) return false;

    Vec<Block*> map(f.blocks.size(), nullptr);
    ValueMap vm(usize(f.next_id));
    clone_region(f, body, map, vm);
    exit->preds.push_back(map[end->id]);
    for (Block* b : body) map[b->id]->hint_cold = true;

    pre->take_last();
    IRBuilder setup(f, pre);
    const int query_group = probe_count();
    Inst* limit = setup.make(Op::And, Ty::I32, {count, setup.constant(Ty::I32, -query_group)});
    Inst* safe = setup.cmp(Op::Ule, count, setup.constant(Ty::I32, -bias));
    safe = setup.make(Op::And, Ty::I32, {safe, setup.cmp(Op::Ne, limit, setup.constant(Ty::I32, 0))});
    // A store may only affect a later key in this batch if it leads
    // the first key by 1..15 bytes. Keep that case on the original loop.
    // In-place and backward stores cannot reach the next four-byte key.
    Inst* base = setup.offset(input, 4 * i64(bias));
    Inst* gap = setup.make(Op::Sub, Ty::I64, {addr->ops[0], base});
    Inst* clear = setup.cmp(Op::Uge, setup.offset(gap, -1), setup.constant(Ty::I64, 4 * key_batch - 1));
    safe = setup.make(Op::And, Ty::I32, {safe, clear});
    // A matching hash width and wrap mask bound every pair below the
    // first query in the same word array. Only widen on the aligned,
    // nonwrapping path. The sole store consumes the original payload.
    Inst* slot = retry->insts.front()->ops[0];
    Inst* next_slot = retry->insts.front()->ops[1];
    Inst* initial = head->terminator()->ops[0]->ops[0];
    Inst* payload = store->ops[1];
    if (slot->op == Op::Shr && slot->ops[1]->is_const() &&
        slot->ops[1]->imm > 1 && slot->ops[1]->imm < 32 &&
        (0xffffffffu >> slot->ops[1]->imm) == u32(next_slot->ops[1]->imm) &&
        bias >= 2ULL * (1 + u32(next_slot->ops[1]->imm)) &&
        initial->block == head && field(initial, input, slot, false) && field(word, input, next_slot, false) &&
        payload->block == end && field(payload, input, selected, true) &&
        selected->ops[pred_index(end, head)] == slot && private_index(f, payload, selected)) {
        Inst* low = setup.make(Op::And, Ty::I64, {input, setup.constant(Ty::I64, 7)});
        safe = setup.make(Op::And, Ty::I32, {safe, setup.cmp(Op::Eq, low, setup.constant(Ty::I64, 0))});
        // The low word feeds both original key tests. Carry the entire
        // record through the join and extract the high word only once.
        Inst* first = load_pair(f, initial);
        pair = load_pair(f, word);
        selected = IRBuilder(f).after_phis(end).make(Op::Phi, Ty::I64);
        for (Block* b : end->preds) add_operand(selected, b == head || b == match ? first : pair);
        auto ib = IRBuilder(f).before(payload);
        Inst* high = ib.make(Op::Shr, Ty::I64, {selected, ib.constant(Ty::I64, 32)});
        payload->mem = Ty::None;
        set_form(payload, Op::Trunc, {high});
    }
    setup.end(safe, head, map[head->id]);
    Block* tail = f.new_block();
    tail->preds = {end};
    end->succs.set(1, tail);
    exit->preds.replace(end, tail);
    IRBuilder rest(f, tail);
    rest.end(rest.cmp(Op::Ne, limit, count), map[head->id], exit);
    map[head->id]->preds.push_back(tail);
    add_operand(vm.get(iv), limit);

    // One byte offset indexes both arrays.
    auto init = IRBuilder(f).before_terminator(pre);
    Inst* stop = init.make(Op::Shl, Ty::I64, {init.make(Op::ZExt, Ty::I64, {limit}), init.constant(Ty::I64, 2)});
    offset = IRBuilder(f).after_phis(head).make(Op::Phi, Ty::I64, {init.constant(Ty::I64, 0)});
    Inst* next = IRBuilder(f).before(cmp).offset(offset, 4 * query_group);
    add_operand(offset, next);
    set_form(cmp, Op::Ne, {next, stop});
    auto q = IRBuilder(f).before(key);
    auto d = IRBuilder(f).before(store);
    set_operand(key, 0, q.make(Op::Add, Ty::I64, {base, offset}));
    set_operand(store, 0, d.make(Op::Add, Ty::I64, {addr->ops[0], offset}));
    write = store;
    eliminate_dead_code(f);
    return true;
}

// When the full run fits, use displacement addressing for the next
// records. The masked step handles the table boundary. Each key test
// still precedes the following load, including the empty-slot check.
constexpr int short_span = 10;
inline Block* linear_probes(Function& f, Block* entry, Block* loop, Block* test, Block* end,
                            Inst* phi, Inst* next, Inst* pair, Inst* key, Inst* out) {
    // Limit the replicated cold code to 12 retries per query. Keep
    // the wrap region smaller when there are fewer than 64 slots.
    const int probe_span = next->ops[1]->imm >= 63 ? 12 : short_span;
    Block *guard = f.new_block(), *step = f.new_block();
    guard->cold = true;
    entry->succs.set(0, guard);
    guard->preds = {entry, test};
    IRBuilder ib(f, guard);
    Inst* index = ib.make(Op::Phi, Ty::I32, {phi->ops[0], next});
    Inst* limit = ib.constant(Ty::I32, next->ops[1]->imm - probe_span);
    ib.end(ib.cmp(Op::Ugt, index, limit), loop, step);

    Block* before = guard;
    Inst* base = pair->ops[0]->ops[0];
    for (int j = 1; j <= probe_span; ++j) {
        Block* check = f.new_block();
        step->cold = check->cold = true;
        step->preds = {before};
        check->preds = {step};
        IRBuilder body(f, step), match(f, check);
        Inst* wide = body.make(Op::ZExt, Ty::I64, {index});
        Inst* bytes = body.make(Op::Shl, Ty::I64, {wide, body.constant(Ty::I64, 3)});
        Inst* addr = body.make(Op::Add, Ty::I64, {base, bytes});
        Inst* record = body.load(Ty::I64, Ty::I64, body.offset(addr, 8 * j));
        record->set_align(8);
        Inst* low = body.make(Op::Trunc, Ty::I32, {record});
        body.end(body.cmp(Op::Ne, low, body.constant(Ty::I32, 0)), check, end);
        for (Block* b : {step, check}) {
            end->preds.push_back(b);
            add_operand(out, record);
        }
        before = check;
        step = j == probe_span ? guard : f.new_block();
        match.end(match.cmp(Op::Ne, low, key), step, end);
    }
    guard->preds.push_back(before);
    auto inc = IRBuilder(f).before_terminator(before);
    add_operand(index, inc.make(Op::Add, Ty::I32, {index, inc.constant(Ty::I32, probe_span)}));
    test->succs.set(0, guard);
    loop->preds = {guard};
    set_form(phi, Op::Copy, {index});
    return guard;
}

inline void expand_queries(Function& f, Block* head, Block* match, Block* entry, Block* retry,
                           Block* end, Inst* key, Inst* write, Inst* offset, Block* guard) {
    Vec<Block*> region = {head, match, entry, retry, end};
    Block* stop = guard ? guard : retry;
    for (Block* b = retry->succs[0]; b != stop; b = b->succs[0]) region.push_back(b);
    if (guard) {
        region.push_back(guard);
        for (Block* b = guard->succs[1]; b != guard; b = b->succs[0]) region.push_back(b);
    }
    Block* last = end;
    Block* exit = end->succs[1];
    Vec<Block*> joins;
    Inst* next = offset->ops[1];
    // The guard's index phi starts at the first hash slot. Only
    // reschedule a direct 32-bit multiply by a constant and logical
    // shift of the already guarded key. Keep all other hashes in place.
    Inst* slot = guard ? guard->insts.front()->ops[0] : nullptr;
    if (slot && (slot->op != Op::Shr || slot->ty != Ty::I32 || !slot->ops[1]->is_const() ||
                 slot->ops[0]->op != Op::Mul || slot->ops[0]->ops[0] != key || !slot->ops[0]->ops[1]->is_const()))
        slot = nullptr;
    const int query_group = probe_count();
    Inst* keys[64] = {key};
    Inst* indices[64] = {};
    for (int j = 1; j < query_group; ++j) {
        Vec<Block*> map(f.blocks.size(), nullptr);
        ValueMap vm(usize(f.next_id));
        vm.set(offset, offset);
        clone_region(f, region, map, vm, head);
        for (Block* b : region) map[b->id]->cold = b->cold;
        Block* h = map[head->id];
        h->preds = {last};
        joins.push_back(h);
        last = map[end->id];
        last->succs.set(0, head);
        for (Inst* op : {vm.get(key), vm.get(write)})
            set_operand(op, 0, IRBuilder(f).before(op).offset(op->ops[0], 4 * j));
        keys[j] = vm.get(key);
        if (slot) indices[j] = vm.get(slot);
        next = vm.get(offset->ops[1]);
    }
    // Only the query words are independent. Keep all record probes
    // after preceding stores, since output can still alias the table.
    for (int i = 0; i < query_group; i += key_batch) {
        auto ib = IRBuilder(f).before_terminator(keys[i]->block);
        for (int j = i + 1; j < i + key_batch; ++j) {
            Inst* word = ib.load(Ty::I32, Ty::I32, ib.offset(key->ops[0], 4 * j));
            word->set_align(1);
            keys[j]->mem = Ty::None;
            set_form(keys[j], Op::Copy, {word});
        }
        // Overlap three independent hash chains with the first table
        // access. The values stay in registers across the collision tests.
        if (slot) {
            Inst* factor = ib.constant(Ty::I32, slot->ops[0]->ops[1]->imm);
            Inst* shift = ib.constant(Ty::I32, slot->ops[1]->imm);
            for (int j = i + 1; j < i + key_batch; ++j) {
                Inst* product = ib.make(Op::Mul, Ty::I32, {keys[j]->ops[0], factor});
                Inst* index = ib.make(Op::Shr, Ty::I32, {product, shift});
                set_form(indices[j], Op::Copy, {index});
            }
        }
    }
    for (Block* h : joins) {
        Block* pred = h->preds[0];
        pred->take_last();
        IRBuilder(f, pred).end(nullptr, h);
    }
    exit->preds.replace(end, last);
    head->preds.replace(end, last);
    set_operand(offset, 1, next);
    eliminate_dead_code(f);
}

// A masked probe can leave on either the sentinel or a key match.
// Preserve both short-circuit branches and every individual load guard.
inline void group_retries(Function& f) {
    for (Block* loop : f.blocks) {
        if (loop->preds.size() != 2 || loop->succs.size() != 2 || loop->in_handler ||
            loop->insts.size() > 16 || loop->count_leading(Op::Phi) != 1 || loop->terminator()->op != Op::CondBr)
            continue;
        Block *test = loop->succs[0], *end = loop->succs[1];
        if (test == end || test == loop || test != loop->preds[1] || test->preds.size() != 1 || test->succs.size() != 2 ||
            test->succs[0] != loop || test->succs[1] != end || test->insts.size() != 2 || test->in_handler ||
            test->terminator()->op != Op::CondBr || end->count_leading(Op::Phi) != 1 || end == loop)
            continue;
        Inst *phi = loop->insts.front(), *next = phi->ops[1], *out = end->insts.front();
        if (phi->ty != Ty::I32 || next->block != loop || next->op != Op::And || !narrow(next) ||
            !rhs(next->ops[0], Op::Add, 1) || next->ops[0]->ops[0] != phi)
            continue;
        Inst *occupied = loop->terminator()->ops[0], *diff = test->terminator()->ops[0];
        if (!rhs(occupied, Op::Ne, 0) || diff->op != Op::Ne || diff != test->insts.front()) continue;
        Inst* word = occupied->ops[0];
        if (word->op != Op::Load || word->block != loop || word->mem != Ty::I32 || diff->ops[0] != word)
            continue;
        Inst* addr = word->ops[0];
        if (addr->op != Op::Add || !rhs(addr->ops[1], Op::Shl, 3)) continue;
        Inst* ext = addr->ops[1]->ops[0];
        if (ext->op != Op::ZExt || ext->ops[0] != next) continue;
        for (Inst* op : loop->insts)
            if (op != phi && op != word && op != loop->terminator() && !is_pure(op->op)) return;
        for (usize j = 0; j < end->preds.size(); ++j)
            if ((end->preds[j] == loop || end->preds[j] == test) && out->ops[j] != next) return;
        for (Inst* u : insts_of(f))
            if (u->block != loop && u->block != test && u != out)
                for (Inst* op : u->ops)
                    if (op->block == loop || op->block == test) return;
        Block* prev = test;
        Inst* slot = next;
        Block* pre = loop->preds[0];
        if (pre->preds.size() != 1 || pre->insts.size() != 1 || pre->terminator()->op != Op::Br) return;
        // Test a first-slot match before checking the sentinel. Both
        // predicates must be private and select the same exit value.
        Block* cmp = pre->preds[0];
        Inst *key = nullptr, *write = nullptr, *offset = nullptr, *pair = nullptr;
        if (cmp->preds.size() == 1 && cmp->insts.size() == 2 && cmp->terminator()->op == Op::CondBr &&
            cmp->succs[0] == pre && cmp->succs[1] == end) {
            Block* first = cmp->preds[0];
            Inst* cb = cmp->insts.front();
            if (first->terminator()->op == Op::CondBr && first->succs[0] == cmp && first->succs[1] == end &&
                cb->op == Op::Ne && cmp->terminator()->ops[0] == cb && cb->ops[1]->block == first) {
                Inst* ca = first->terminator()->ops[0];
                if (rhs(ca, Op::Ne, 0) && ca->ops[0] == cb->ops[0] && ca->block == first &&
                    first->insts[first->insts.size() - 2] == ca &&
                    out->ops[pred_index(end, first)] == out->ops[pred_index(end, cmp)]) {
                    for (Inst* u : insts_of(f))
                        for (Inst* op : u->ops)
                            if ((op == ca && u != first->terminator()) ||
                                (op == cb && u != cmp->terminator())) return;
                    Inst* zero = ca->ops[1];
                    set_operand(ca, 1, cb->ops[1]);
                    set_operand(cb, 1, zero);
                    if (is_pow2(next->ops[1]->imm + 1) &&
                        group_queries(f, first, cmp, pre, loop, test, end, ca->ops[1], write, offset, word, out, pair))
                        key = ca->ops[1];
                }
            }
        }
        // Position the retry path after the common payload access.
        pre->cold = loop->cold = test->cold = true;
        Block* guard = nullptr;
        if (pair && diff->ops[1] == key && next->ops[1]->imm >= short_span) {
            guard = linear_probes(f, pre, loop, test, end, phi, next, pair, key, out);
        } else {
            // For a low-bit mask M, ((i & M) + j) & M == (i + j) & M.
            // Use two retries per grouped query to bound code growth, four
            // for independent probes in isolation. Keep every load
            // behind the preceding sentinel and key checks. Sparse masks
            // still need the serial recurrence.
            Inst* inc = next->ops[0];
            const bool independent = inc->block == loop && uses_in(f, inc) == 1 && is_pow2(next->ops[1]->imm + 1);
            const int probes = independent ? (key ? 2 : 4) : 3;
            for (int j = 1; j < probes; ++j) {
                Block *copy = f.new_block(), *check = f.new_block();
                copy->cold = check->cold = true;
                ValueMap vm;
                vm.set(phi, slot);
                for (Inst* op : loop->insts)
                    if (op != phi) clone_mapped(f, op, copy, vm);
                for (Inst* op : test->insts) clone_mapped(f, op, check, vm);
                if (independent) {
                    Inst* sum = vm.get(inc);
                    sum->drop_ub_flags();
                    set_operand(sum, 0, phi);
                    set_operand(sum, 1, IRBuilder(f).entry_const(Ty::I32, j + 1));
                }
                copy->preds = {prev};
                copy->succs = {check, end};
                check->preds = {copy};
                check->succs = {loop, end};
                prev->succs.set(0, copy);
                slot = vm.get(next);
                for (Block* b : {copy, check}) {
                    end->preds.push_back(b);
                    add_operand(out, pair ? vm.get(pair) : slot);
                }
                prev = check;
            }
            loop->preds.replace(test, prev);
            set_operand(phi, 1, slot);
        }
        if (key) expand_queries(f, key->block, cmp, pre, loop, end, key, write, offset, guard);
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "masked probes");
        }
        return;
    }
}

inline void lower(Function& f) {
    Vec<Inst*> accesses;
    for (Inst* i : insts_of(f))
        if (i->op == Op::Load && i->mem == Ty::I32 && i->block->loop_depth) accesses.push_back(i);
    bool changed = false;
    for (Inst* i : accesses) {
        Inst* addr = i->ops[0];
        if (addr->op != Op::Add || addr->ty != Ty::I64 || !rhs(addr->ops[1], Op::Shl, 2)) continue;
        Inst* word = addr->ops[1]->ops[0];
        IRBuilder ib = IRBuilder(f).before(i);
        Inst* index = nullptr;
        bool odd = false;
        if (rhs(word, Op::Shl, 1))
            index = word->ops[0];
        else if (word->op == Op::ZExt && rhs(word->ops[0], Op::Add, 1) && rhs(word->ops[0]->ops[0], Op::Shl, 1)) {
            Inst* slot = word->ops[0]->ops[0]->ops[0];
            if (slot->op != Op::Phi || slot->ty != Ty::I32 || !std::all_of(slot->ops.begin(), slot->ops.end(), narrow))
                continue;
            index = ib.make(Op::ZExt, Ty::I64, {slot});
            odd = true;
        } else
            continue;
        Inst* off = ib.make(Op::Shl, Ty::I64, {index, ib.constant(Ty::I64, 3)});
        Inst* p = ib.make(Op::Add, Ty::I64, {addr->ops[0], off});
        set_operand(i, 0, odd ? ib.offset(p, 4) : p);
        changed = true;
    }
    if (changed) {
        eliminate_dead_code(f);
        if constexpr (target_os_windows) group_retries(f);
    }
}
} // namespace Ftl::Backend::ScaledAccess
