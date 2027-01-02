// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::Record {
using namespace IR;
using WordLoops::rhs;

// Find the first word of the same two-word record on each incoming path.
inline Inst* record_key(Block* pred, Inst* base, Inst* slot) {
    if (slot->ty != Ty::I32 || slot->block != pred) return nullptr;
    for (Inst* i : pred->insts) {
        if (i->op != Op::Load || i->mem != Ty::I32) continue;
        Inst* p = i->ops[0];
        if (p->block != pred || p->op != Op::Add || p->ty != Ty::I64 || p->ops[0] != base) continue;
        // The record and word scales may already be folded into one shift.
        Inst* scale = p->ops[1];
        Inst* ext;
        if (rhs(scale, Op::Shl, 3)) ext = scale->ops[0];
        else if (rhs(scale, Op::Shl, 2) && rhs(scale->ops[0], Op::Shl, 1)) ext = scale->ops[0]->ops[0];
        else continue;
        if (ext->op == Op::ZExt && ext->ops[0] == slot) return i;
    }
    return nullptr;
}

// A longer retry sequence saves range checks on dense A76 tables. Keep
// the shorter group when the final wrap region would exceed a quarter
// of the table, or when records cannot be read as a single doubleword.
constexpr int long_span = 46;
inline bool wide_probes(u32 mask) { return a64_cortex_a76 && mask + 1 >= 4 * long_span; }
// Group sizes must be powers of two for the tail mask.
inline int query_group(u32 mask, bool packed) {
    // More distinct first-probe sites help on long streams. Only
    // expand the large aligned-record layout, not every masked loop.
    if (target_os_macos) {
        if (!packed || mask < 255) return 64;
        if (cpu_tune.probe_group) return cpu_tune.probe_group;
        // Limit replicated probe sites on smaller instruction caches.
        if (cpu_tune.l1i && cpu_tune.l1i < 128) return 128;
        return cpu_tune.l1i >= 192 && cpu_tune.line == 128 ? 512 : 256;
    }
    return packed && wide_probes(mask) ? 32 : 16;
}

// Keep eight independent query words live on Apple. On the A76
// the disjoint path can also prepare several hashes together.
constexpr int apple_keys = 8;

inline void group_queries(Function& f, Block* head, Block* entry, Block* retry, Block* end, Block* guard,
                          int count, Inst* key, Inst* origin) {
    Vec<Block*> region = {head, entry, retry, end};
    if (guard) {
        region.push_back(guard);
        // Include both paths back to the range guard.
        for (Block* b = retry->succs[0]; b != guard; b = b->succs[0]) region.push_back(b);
        for (Block* b = guard->succs[1]; b != guard; b = b->succs[0]) region.push_back(b);
    } else {
        for (Block* b = retry->succs[0]; b != retry; b = b->succs[0]) region.push_back(b);
    }
    Vec<Inst*> next;
    for (Inst* p : head->phis()) next.push_back(p->ops[1]);
    Block* last = end;
    Block* exit = end->succs[1];
    Vec<Block*> joins;
    Vec<Inst*> keys, indices;
    if (key) keys.push_back(key);
    for (int j = 1; j < count; ++j) {
        Vec<Block*> map(f.blocks.size(), nullptr);
        ValueMap vm(usize(f.next_id));
        usize ix = 0;
        for (Inst* p : head->phis()) vm.set(p, next[ix++]);
        clone_region(f, region, map, vm, head);
        for (Block* b : region) map[b->id]->hint_cold = b->hint_cold;
        Block* h = map[head->id];
        if (key) keys.push_back(vm.get(key));
        if (origin) indices.push_back(vm.get(origin));
        h->preds = {last};
        joins.push_back(h);
        last = map[end->id];
        last->succs.set(0, head);
        ix = 0;
        for (Inst* p : head->phis()) next[ix++] = vm.get(p->ops[1]);
    }
    // Keep the original region intact until all copies are made.
    for (Block* h : joins) {
        Block* pred = h->preds[0];
        pred->take_last();
        IRBuilder(f, pred).end(nullptr, h);
    }
    exit->preds.replace(end, last);
    head->preds.replace(end, last);
    usize ix = 0;
    for (Inst* p : head->phis()) set_operand(p, 1, next[ix++]);
    if (key) {
        // Use fixed offsets from one cursor. Only query loads move.
        // Table reads stay behind all preceding stores and probe tests.
        Inst* cursor = key->ops[0];
        // With constant hashes, start the next six loads three probes
        // early. Issue their multiplies one probe early so the loads
        // have time to arrive. Fold a final partial batch into its
        // predecessor instead of starting another pipeline at the exit.
        const int batch = target_os_macos ? apple_keys : (origin ? 6 : 16);
        auto issue = [&](int j, int ahead) {
            int start = j - j % batch;
            if (origin && start) {
                if (start + batch > count) start -= batch;
                if (start) start -= ahead;
            }
            return keys[start]->block;
        };
        for (int j = 1; j < count; ++j) {
            Inst* load = keys[j];
            if (!origin && j % batch == 0) {
                set_operand(load, 0, IRBuilder(f).before(load).offset(cursor, 4 * j));
                continue;
            }
            auto ib = IRBuilder(f).before_terminator(issue(j, 3));
            Inst* word = ib.load(Ty::I32, Ty::I32, ib.offset(cursor, 4 * j));
            word->set_align(1);
            load->mem = Ty::None;
            set_form(load, Op::Copy, {word});
        }
        // Interleave independent multiply/shift chains with the first
        // probe. Keep the keys live for the equality tests and the
        // indices for retries. No record read crosses an output store.
        if (origin) {
            Inst* factor = IRBuilder(f).entry_const(Ty::I32, origin->ops[0]->ops[1]->imm);
            Inst* shift = IRBuilder(f).entry_const(Ty::I32, origin->ops[1]->imm);
            for (int j = 1; j < count; ++j) {
                auto ib = IRBuilder(f).before_terminator(issue(j, 1));
                Inst* product = ib.make(Op::Mul, Ty::I32, {keys[j]->ops[0], factor});
                Inst* slot = ib.make(Op::Shr, Ty::I32, {product, shift});
                set_form(indices[j - 1], Op::Copy, {slot});
            }
        }
        set_operand(cursor, 1, IRBuilder(f).before_terminator(last).offset(cursor, 4 * count));
    }
}

// Use streaming cursors when all biased subscripts fit in 32 bits.
// The compact path preserves original indexing on wrap. Only the
// guarded query batches may read ahead of a result store.
inline bool stream_queries(Function& f, Inst* origin, Block* retry, Block* end, Inst* base, u32 mask,
                           bool& grouped, bool& packed, Inst*& preload) {
    Inst* hash = origin->ops[0];
    if (hash->op != Op::Mul) return false;
    Inst* key = hash->ops[0];
    Block* head = origin->block;
    if (hash->block != head || key->op != Op::Load || key->block != head || head->preds.size() != 2 || head->preds[1] != end ||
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
    Block* entry = retry->preds[0];
    Block* exit = end->succs[1];
    Inst* input = key->ops[0]->ops[0];
    u32 bias = u32(pos->ops[1]->imm);
    if (!bias || input->op != Op::Arg || pre->succs.size() != 1 || head->succs.size() != 2 ||
        head->succs[0] != entry || head->succs[1] != end || entry->preds.size() != 1 ||
        entry->succs.size() != 1 || entry->succs[0] != retry || end->preds.size() != 2)
        return false;
    Vec<Block*> body = {head, entry, retry, end};
    auto inside = [&](Block* b) { return b == head || b == entry || b == retry || b == end; };
    if (inside(pre) || inside(exit)) return false;
    for (Block* b : body) {
        if (b->in_handler || b->insts.size() > 32) return false;
        for (Inst* i : b->insts)
            if (i != b->terminator() && i->op != Op::Phi && i->op != Op::Load && i != store && !is_pure(i->op))
                return false;
    }
    for (Inst* i : insts_of(f))
        if (!inside(i->block))
            for (usize j = 0; j < i->ops.size(); ++j)
                if (inside(i->ops[j]->block) && (i->block != exit || i->op != Op::Phi || exit->preds[j] != end))
                    return false;

    // The compact loop can take a tail index only if it has no
    // other loop-carried state and the exit needs no merged result.
    grouped = (target_os_macos || a64_cortex_a76) && !exit->count_leading(Op::Phi) &&
              head->count_leading(Op::Phi) == 1;
    // A query in the same word array beyond the largest possible
    // record proves both halves readable. Only use this fact on the
    // non-wrapping path. Check store order separately before widening.
    packed = grouped && input == base && bias >= 2 * (mask + 1);
    // Copy only the compact loop, before unrolling the retries.
    Vec<Block*> map(f.blocks.size(), nullptr);
    ValueMap vm(usize(f.next_id));
    clone_region(f, body, map, vm);
    usize edge = pred_index(exit, end);
    exit->preds.push_back(map[end->id]);
    for (Inst* i : exit->phis()) add_operand(i, vm.get(i->ops[edge]));
    for (Block* b : body) map[b->id]->hint_cold = true;

    pre->take_last();
    IRBuilder setup(f, pre);
    Inst* out = IRBuilder(f).after_phis(head).make(Op::Phi, Ty::I64, {addr->ops[0]});
    Inst* first = setup.offset(input, 4 * i64(bias));
    int group = query_group(mask, packed);
    Inst* limit = grouped ? setup.make(Op::And, Ty::I32, {count, setup.constant(Ty::I32, -group)}) : count;
    Inst* stop = WordLoops::plus(setup, addr->ops[0], WordLoops::bytes(setup, limit));
    Inst* finish = IRBuilder(f).before(iv->ops[1]).offset(out, 4);
    set_operand(store, 0, out);
    add_operand(out, finish);
    set_form(cmp, Op::Ne, {finish, stop});
    Inst* query = IRBuilder(f).after_phis(head).make(Op::Phi, Ty::I64, {first});
    set_operand(key, 0, query);
    add_operand(query, IRBuilder(f).before(hash).offset(query, 4));
    // The last subscript is bias + count - 1. Equality here is safe.
    Inst* safe = setup.cmp(Op::Ule, count, setup.constant(Ty::I32, -bias));
    if (grouped) {
        safe = setup.make(Op::And, Ty::I32, {safe, setup.cmp(Op::Uge, count, setup.constant(Ty::I32, group))});
        if (packed) {
            const bool batch = target_os_macos ? mask >= 255 : wide_probes(mask);
            if (batch && key->ty == Ty::I32 && key->mem == Ty::I32) {
                Inst* clear;
                if constexpr (target_os_macos) {
                    // A forward store into the next seven keys would
                    // change a preloaded value. Ignore top-byte tags
                    // only for comparison. Zero and backward gaps are safe.
                    auto address = [&](Inst* ptr) {
                        return setup.make(Op::And, Ty::I64, {ptr, setup.constant(Ty::I64, 0x00ffffffffffffffLL)});
                    };
                    Inst* gap = setup.make(Op::Sub, Ty::I64, {address(addr->ops[0]), address(first)});
                    clear = setup.cmp(Op::Uge, setup.offset(gap, -1), setup.constant(Ty::I64, 4 * apple_keys - 1));
                } else {
                    Inst* size = WordLoops::bytes(setup, count);
                    clear = WordLoops::separate(setup, first, size, addr->ops[0], size);
                }
                safe = setup.make(Op::And, Ty::I32, {safe, clear});
                preload = key;
            }
            // Keep each widened access within one aligned doubleword.
            Inst* bits = setup.make(Op::And, Ty::I64, {input, setup.constant(Ty::I64, 7)});
            safe = setup.make(Op::And, Ty::I32, {safe, setup.cmp(Op::Eq, bits, setup.constant(Ty::I64, 0))});
        }
        Block* tail = f.new_block();
        tail->preds = {end};
        end->succs.set(1, tail);
        exit->preds.replace(end, tail);
        IRBuilder rest(f, tail);
        rest.end(rest.cmp(Op::Ne, limit, count), map[head->id], exit);
        map[head->id]->preds.push_back(tail);
        add_operand(vm.get(iv), limit);
    }
    setup.end(safe, head, map[head->id]);
    // Place the query load through the first mismatch branch in one
    // aligned 32-byte span for the common multiply/shift hash.
    f.align = max<u32>(32, f.align);
    head->align_loop32 = true;
    eliminate_dead_code(f);
    return true;
}

// Use the record number directly in LDR Xt, [Xbase, Windex, UXTW #3].
// On little-endian AArch64 targets the low word feeds the original key
// test and the high word is the payload, including for an empty slot.
inline Inst* load_pair(Function& f, Inst* key, Inst* index) {
    Inst* addr = key->ops[0];
    auto ib = IRBuilder(f).before(addr);
    Inst* ext = ib.make(Op::ZExt, Ty::I64, {index});
    set_operand(addr, 1, ib.make(Op::Shl, Ty::I64, {ext, ib.constant(Ty::I64, 3)}));
    Inst* full = IRBuilder(f).before(key).load(Ty::I64, Ty::I64, addr);
    full->set_align(8);
    key->mem = Ty::None;
    set_form(key, Op::Trunc, {full});
    return full;
}

// AArch64 can issue loads at constant offsets from a single record
// address. Prove the whole run is in range, but keep the original
// termination test before every subsequent load. Near the end of the
// table the masked loop can cross slot zero before checking again.
constexpr int short_span = target_os_macos ? 11 : 18;
inline Block* linear_probes(Function& f, Block* entry, Block* loop, Block* end, Inst* base, u32 mask,
                            Inst* origin, Inst* slot, Inst* next, Inst* pair, Inst* selected) {
    // Amortize the range test over 16 retries for larger Apple
    // tables. Keep the masked wrap region short on small tables.
    const int probe_span = target_os_macos && mask >= 63 ? 16 : wide_probes(mask) ? long_span : short_span;
    Block *guard = f.new_block(), *step = f.new_block();
    guard->hint_cold = true;
    entry->succs.set(0, guard);
    guard->preds = {entry, loop};
    IRBuilder test(f, guard);
    Inst* index = test.make(Op::Phi, Ty::I32, {origin, next});
    test.end(test.cmp(Op::Ugt, index, test.constant(Ty::I32, mask - probe_span)), loop, step);

    Block* before = guard;
    Inst *ptr = nullptr, *previous = index;
    for (int j = 1; j <= probe_span; ++j) {
        step->hint_cold = true;
        step->preds = {before};
        IRBuilder ib(f, step);
        if (!ptr) {
            Inst* ext = ib.make(Op::ZExt, Ty::I64, {index});
            Inst* bytes = ib.make(Op::Shl, Ty::I64, {ext, ib.constant(Ty::I64, 3)});
            ptr = ib.make(Op::Add, Ty::I64, {base, bytes});
        }
        ValueMap vm;
        vm.set(slot, previous);
        for (Inst* i : loop->insts) {
            if (i == slot) continue;
            if (i == pair) {
                Inst* record = ib.load(Ty::I64, Ty::I64, ib.offset(ptr, 8 * j));
                record->set_align(8);
                vm.set(i, record);
            } else clone_mapped(f, i, step, vm);
        }
        previous = vm.get(next);
        end->preds.push_back(step);
        add_operand(selected, vm.get(pair));
        before = step;
        step = j == probe_span ? guard : f.new_block();
        before->succs = {step, end};
    }
    guard->preds.push_back(before);
    auto inc = IRBuilder(f).before_terminator(before);
    add_operand(index, inc.make(Op::Add, Ty::I32, {index, inc.constant(Ty::I32, probe_span)}));
    // Amortize the range test across four masked retries on large
    // A76 tables. Every step still tests for a hit or an empty slot
    // before loading the next record, even across a wrap.
    Block* last = loop;
    Inst* pos = next;
    if (wide_probes(mask)) {
        for (int k = 1; k < 4; ++k) {
            Block* copy = f.new_block();
            copy->hint_cold = true;
            copy->preds = {last};
            last->succs.set(0, copy);
            ValueMap vm;
            vm.set(slot, pos);
            for (Inst* i : loop->insts)
                if (i != slot) clone_mapped(f, i, copy, vm);
            pos = vm.get(next);
            end->preds.push_back(copy);
            add_operand(selected, vm.get(pair));
            copy->succs = {guard, end};
            last = copy;
        }
        guard->preds.replace(loop, last);
        set_operand(index, 1, pos);
    }
    last->succs.set(0, guard);
    loop->preds = {guard};
    set_form(slot, Op::Copy, {index});
    return guard;
}

inline void lower(Function& f) {
    for (Inst* load : insts_of(f)) {
        if (load->op != Op::Load || load->mem != Ty::I32) continue;
        Inst* index = WordLoops::index_of(load->ops[0]);
        if (!index || !rhs(index, Op::Add, 1) || !rhs(index->ops[0], Op::Shl, 1)) continue;
        Inst* slot = index->ops[0]->ops[0];
        if (slot->op != Op::Phi || slot->block != load->block || slot->ops.size() != 2) continue;
        Inst* base = load->ops[0]->ops[0];
        Inst* a = record_key(slot->block->preds[0], base, slot->ops[0]);
        Inst* b = record_key(slot->block->preds[1], base, slot->ops[1]);
        if (!a || !b || a == b) continue;
        unsigned first = slot->ops[0]->op == Op::Shr ? 0 : 1;
        Inst* initial = slot->ops[first];
        Inst* probe = slot->ops[1 - first];
        // The indices must fit 29 bits so the shift to a byte offset
        // is exact. The mask discards any carry from the increment.
        if (initial->op != Op::Shr || !initial->ops[1]->is_const() || initial->ops[1]->imm < 3 ||
            initial->ops[1]->imm >= 32 || probe->op != Op::And || !probe->ops[1]->is_const() ||
            u32(probe->ops[1]->imm) > 0x1fffffffu || !rhs(probe->ops[0], Op::Add, 1))
            continue;
        Inst* phi = probe->ops[0]->ops[0];
        if (phi->op != Op::Phi || phi->ops.size() != 2 || phi->block != probe->block || phi->ops[0] != initial ||
            phi->ops[1] != probe || base->op != Op::Arg)
            continue;
        Block *loop = probe->block, *end = slot->block;
        if (loop->preds.size() != 2 || loop->preds[1] != loop || loop->succs.size() != 2 || loop->succs[0] != loop ||
            loop->succs[1] != end || loop->terminator()->op != Op::CondBr || initial->block == loop ||
            base->block != f.blocks[0] || loop->in_handler)
            continue;
        Inst* init_addr = (first ? b : a)->ops[0];
        Inst* loop_addr = (first ? a : b)->ops[0];
        auto start = IRBuilder(f).before(init_addr);
        // A contiguous wrap mask matching the hash width lets every
        // retry use the same unmasked origin. Keeping three extra low
        // bits is harmless: increments are multiples of eight and the
        // mask drops those bits before every memory access.
        const bool independent = (a64_cortex_a76 || target_os_macos) &&
                                 u32(probe->ops[1]->imm) == (~u32{0} >> initial->ops[1]->imm);
        Inst *origin, *init_off;
        if (independent) {
            origin = start.make(Op::Shr, Ty::I32, {initial->ops[0], start.constant(Ty::I32, initial->ops[1]->imm - 3)});
            init_off = start.make(Op::And, Ty::I32, {origin, start.constant(Ty::I32, 8 * probe->ops[1]->imm)});
        } else
            origin = init_off = start.make(Op::Shl, Ty::I32, {initial, start.constant(Ty::I32, 3)});
        Inst* byte = IRBuilder(f).after_phis(probe->block).make(Op::Phi, Ty::I32, {origin});
        auto body = IRBuilder(f).before(loop_addr);
        Inst* sum = body.make(Op::Add, Ty::I32, {byte, body.constant(Ty::I32, 8)});
        Inst* next = body.make(Op::And, Ty::I32, {sum, body.constant(Ty::I32, 8 * probe->ops[1]->imm)});
        add_operand(byte, next);
        set_operand(init_addr, 1, start.make(Op::ZExt, Ty::I64, {init_off}));
        set_operand(loop_addr, 1, body.make(Op::ZExt, Ty::I64, {next}));
        Inst* selected = IRBuilder(f)
                             .after_phis(slot->block)
                             .make(Op::Phi, Ty::I32, {first ? next : init_off, first ? init_off : next});
        Inst* value = IRBuilder(f).before_terminator(f.blocks[0]).offset(base, 4);
        auto result = IRBuilder(f).before(load);
        set_operand(load, 0, result.make(Op::Add, Ty::I64, {value, result.make(Op::ZExt, Ty::I64, {selected})}));
        eliminate_dead_code(f);
        // Keep a single scaled recurrence. Clone only small, read-only
        // probes with one live-out. Every load retains its own guard.
        if (loop->insts.size() > 20 || loop->count_leading(Op::Phi) != 1 || end->count_leading(Op::Phi) != 1) return;
        for (Inst* op : loop->insts)
            if (op != byte && op != loop->terminator() && op->op != Op::Load && !is_pure(op->op)) return;
        for (Inst* u : insts_of(f))
            if (u->block != loop && u != selected)
                for (Inst* op : u->ops)
                    if (op->block == loop) return;
        // Lay out the first hit and payload store contiguously. Send
        // only nonzero mismatches to the out-of-line retry group.
        loop->hint_cold = true;
        Block* prev = loop;
        Inst* offset = next;
        Inst* carry = next;
        bool grouped = false, packed = false;
        const u32 mask = u32(next->ops[1]->imm) >> 3;
        Block* entry = loop->preds[0];
        Inst* preload = nullptr;
        const bool streaming = independent && stream_queries(f, origin, loop, end, base, mask, grouped, packed, preload);
        Inst* pair = nullptr;
        if (packed && !a->dead && !b->dead && load->ty == Ty::I32 && a->ty == Ty::I32 && b->ty == Ty::I32 &&
            uses_in(f, init_addr) == 1 && uses_in(f, loop_addr) == 1) {
            // stream_queries permits just one store. It must still be
            // after the payload read, since the output may alias the table.
            bool before_store = false;
            for (Inst* i : end->insts) {
                if (i->op == Op::Store) break;
                if (i == load) before_store = true;
            }
            if (before_store) {
                auto constant = [&](i64 v) { return IRBuilder(f).entry_const(Ty::I32, v); };
                set_operand(origin, 1, constant(origin->ops[1]->imm + 3));
                set_operand(sum, 1, constant(1));
                set_operand(next, 1, constant(mask));
                Inst* first_pair = load_pair(f, first ? b : a, origin);
                pair = load_pair(f, first ? a : b, next);
                selected = IRBuilder(f).after_phis(end).make(Op::Phi, Ty::I64,
                    {first ? pair : first_pair, first ? first_pair : pair});
                auto payload = IRBuilder(f).before(load);
                Inst* high = payload.make(Op::Shr, Ty::I64, {selected, payload.constant(Ty::I64, 32)});
                load->mem = Ty::None;
                set_form(load, Op::Trunc, {high});
                eliminate_dead_code(f);
            }
        }
        Block* guard = nullptr;
        if (pair && mask >= short_span) {
            guard = linear_probes(f, entry, loop, end, base, mask, origin, byte, next, pair, selected);
        } else {
            // Small tables and unpaired loads retain masked retries.
            const int probes = grouped ? (a64_cortex_a76 ? 5 : 2) : streaming ? (a64_cortex_a76 ? 58 : 8) : 5;
            for (int j = 1; j < probes; ++j) {
                Block* copy = f.new_block();
                copy->hint_cold = true;
                ValueMap vm;
                vm.set(byte, offset);
                for (Inst* op : loop->insts)
                    if (op != byte) clone_mapped(f, op, copy, vm);
                if (independent) {
                    // Break the serial add/mask chain without speculating
                    // a single load across a key or empty-slot test.
                    set_operand(vm.get(sum), 0, byte);
                    set_operand(vm.get(sum), 1, IRBuilder(f).entry_const(Ty::I32, (pair ? 1 : 8) * (j + 1)));
                }
                copy->preds = {prev};
                copy->succs = {loop, end};
                prev->succs.set(0, copy);
                end->preds.push_back(copy);
                offset = vm.get(next);
                carry = independent ? vm.get(sum) : offset;
                add_operand(selected, pair ? vm.get(pair) : offset);
                prev = copy;
            }
            loop->preds.replace(loop, prev);
            set_operand(byte, 1, carry);
        }
        if (grouped) {
            Inst* index = nullptr;
            if (a64_cortex_a76 && preload && pair && origin->ops[0]->ops[1]->is_const())
                index = origin;
            group_queries(f, entry->preds[0], entry, loop, end, guard, query_group(mask, packed), preload, index);
        }
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "probe");
        }
        return;
    }
}
} // namespace Ftl::Backend::Record
