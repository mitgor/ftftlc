// MIT License, see LICENSE
#pragma once

#include "ir/cfg.h"
#include "ir/passes.h"
#include "ir/util.h"

namespace Ftl::Backend::IeeeCrc {
using namespace IR;

inline bool rhs(const Inst* i, Op op, i64 k) {
    return i->op == op && i->ops[1]->is_const(k);
}

// The reflected IEEE recurrence. In each four-step group simplify() may
// take feedback bits directly from the initial state. The lowest set bit
// of the polynomial is bit 5, so none of those bits can depend on feedback.
inline Inst* group(Inst* end) {
    Inst* bits[4];
    Inst* state[4];
    for (int j = 3; j >= 0; --j) {
        if (end->op != Op::Xor || end->ty != Ty::I32) return nullptr;
        Inst *shift = end->ops[0], *mask = end->ops[1];
        if (!rhs(shift, Op::Shr, 1) || !rhs(mask, Op::And, i32(0xedb88320u))) return nullptr;
        Inst* neg = mask->ops[0];
        if (neg->op != Op::Sub || !neg->ops[0]->is_const(0) || !rhs(neg->ops[1], Op::And, 1)) return nullptr;
        bits[j] = neg->ops[1]->ops[0];
        end = state[j] = shift->ops[0];
    }
    for (int j = 0; j < 4; ++j) {
        Inst* bit = bits[j];
        int remaining = j;
        while (bit != state[remaining]) {
            if (bit->op != Op::Shr || !bit->ops[1]->is_const()) return nullptr;
            i64 shift = bit->ops[1]->imm;
            if (shift <= 0 || shift > remaining) return nullptr;
            remaining -= int(shift);
            bit = bit->ops[0];
        }
    }
    return end;
}

inline Inst* table_base(Inst* addr, Inst* index) {
    if (addr->op != Op::Add || addr->ty != Ty::I64 || !rhs(addr->ops[1], Op::Shl, 2)) return nullptr;
    Inst* ext = addr->ops[1]->ops[0];
    if (ext->op != Op::ZExt || ext->ops[0] != index) return nullptr;
    return addr->ops[0];
}

// Require the entire [0,256) initializer, a stable base and exactly one
// ordinary write per iteration. Volatile/atomic accesses are Syscalls.
inline Inst* table(Block* b, Inst*& store) {
    if (b->preds.size() != 2 || b->preds[1] != b || b->succs.size() != 2 || b->succs[0] != b
        || b->terminator()->op != Op::CondBr) return nullptr;
    Inst* test = b->terminator()->ops[0];
    if (!rhs(test, Op::Ult, 256) || !rhs(test->ops[0], Op::Add, 1)) return nullptr;
    Inst* i = test->ops[0]->ops[0];
    if (i->op != Op::Phi || i->block != b || i->ty != Ty::I32 || !i->ops[0]->is_const(0)
        || i->ops[1] != test->ops[0]) return nullptr;
    store = nullptr;
    for (Inst* u : b->insts) {
        if (u->op == Op::Store) {
            if (store || u->mem != Ty::I32) return nullptr;
            store = u;
        } else if (u->op != Op::Phi && u->op != Op::CondBr && !is_pure(u->op)) return nullptr;
    }
    if (!store) return nullptr;
    Inst* base = table_base(store->ops[0], i);
    if (!base || base->block == b) return nullptr;
    Inst* value = store->ops[1];
    if (value->op == Op::GOp && value->imm == i64(GOpKind::IeeeCrc) &&
        value->ops[0]->is_const(0) && value->ops[1] == i) return base;
    Inst* half = group(value);
    return half && group(half) == i ? base : nullptr;
}

// Given a proven table, recover CRC(state, byte) from
// table[(state ^ byte) & 255] ^ (state >> 8).
inline Inst* byte_step(Inst* v, Inst* base, Inst*& state, Inst*& byte) {
    if (v->op != Op::Xor || v->ty != Ty::I32 || !rhs(v->ops[1], Op::Shr, 8)) return nullptr;
    state = v->ops[1]->ops[0];
    Inst* load = v->ops[0];
    if (load->op != Op::Load || load->mem != Ty::I32) return nullptr;
    Inst* addr = load->ops[0];
    if (addr->op != Op::Add || !rhs(addr->ops[1], Op::Shl, 2)) return nullptr;
    Inst* ext = addr->ops[1]->ops[0];
    if (ext->op != Op::ZExt || !rhs(ext->ops[0], Op::And, 255)
        || table_base(addr, ext->ops[0]) != base) return nullptr;
    Inst* mix = ext->ops[0]->ops[0];
    if (mix->op != Op::Xor || mix->ops[0] != state) return nullptr;
    byte = mix->ops[1];
    if (byte->op != Op::Load || byte->mem != Ty::I8 || byte->ty != Ty::I32) return nullptr;
    return load;
}

inline void crc(Inst* v, Inst* state, Inst* data) {
    set_form(v, Op::GOp, {state, data});
    v->drop_ub_flags();
    v->imm = i64(GOpKind::IeeeCrc);
}

inline void materialize(Function& f, Block* b, Inst* st) {
    if (st->ops[1]->op == Op::GOp) return;
    IRBuilder ib = IRBuilder(f).before(st);
    Inst* index = b->terminator()->ops[0]->ops[0]->ops[0];
    Inst* value = ib.make(Op::GOp, Ty::I32, {ib.constant(Ty::I32, 0), index});
    value->imm = i64(GOpKind::IeeeCrc);
    set_operand(st, 1, value);
}

// Recognize the initializer before generic counter widening and XOR
// reassociation obscure its eight steps. A zero-seeded CRC32B computes
// exactly the stored word. Recheck the loop and all uses after unrolling.
inline void recognize(Function& f) {
    bool changed = false;
    for (Block* b : f.blocks) {
        Inst* store;
        if (!table(b, store) || store->ops[1]->op == Op::GOp) continue;
        materialize(f, b, store);
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
}

// Walk a single-entry, store-free corridor from the initializer to a
// two-byte loop. Do not infer the contents of a caller-supplied table.
inline Block* next(Block* b, usize edge) {
    if (b->succs.size() <= edge) return nullptr;
    Block* s = b->succs[edge];
    if (s->preds.size() != 1) return nullptr;
    for (Inst* i : s->insts)
        if (!is_terminator(i->op) && !is_pure(i->op)) return nullptr;
    return s;
}

inline Inst* input_base(Inst* byte, Inst* index) {
    Inst* addr = byte->ops[0];
    if (addr->op != Op::Add || addr->ty != Ty::I64) return nullptr;
    Inst* ext = addr->ops[1];
    return ext->op == Op::ZExt && ext->ops[0] == index ? addr->ops[0] : nullptr;
}

inline void bulk(Function& f, Block* init, Inst* base, u32 alignment = 1, bool allow_preheader = false, unsigned words = 1) {
    Block* check = next(init, 1);
    if (!check || check->terminator()->op != Op::CondBr) return;
    Block* guard = next(check, 0);
    if ((alignment > 1 || allow_preheader) && guard && guard->terminator()->op == Op::Br) guard = next(guard, 0);
    if (!guard || guard->terminator()->op != Op::CondBr || !rhs(guard->terminator()->ops[0], Op::Uge, 2)) return;
    Inst* n = guard->terminator()->ops[0]->ops[0];
    if (n->ty != Ty::I32) return;
    Block* pre = next(guard, 0);
    if (!pre || pre->terminator()->op != Op::Br) return;
    Block* loop = pre->succs[0];
    if (loop->preds.size() != 2 || loop->preds[0] != pre || loop->preds[1] != loop
        || loop->terminator()->op != Op::CondBr || loop->succs[0] != loop
        || loop->count_leading(Op::Phi) != 2) return;
    Inst *acc = loop->insts[0], *idx = loop->insts[1];
    Inst *out = acc->ops[1], *inc = idx->ops[1], *test = loop->terminator()->ops[0];
    if (idx->ty != Ty::I32 || !idx->ops[0]->is_const(0) || !rhs(inc, Op::Add, 2)
        || inc->ops[0] != idx || test->op != Op::Ult || test->ops[0] != inc
        || !rhs(test->ops[1], Op::Add, -1) || test->ops[1]->ops[0] != n) return;
    Inst *mid, *seed, *lo, *hi;
    Inst* second = byte_step(out, base, mid, hi);
    if (!second) return;
    Inst* first = byte_step(mid, base, seed, lo);
    if (!first || seed != acc || hi->ops[0]->op != Op::Add) return;
    Inst* input = input_base(lo, idx);
    if (alignment > 1 && (!input || input->op != Op::Arg)) return;
    Inst* ext = hi->ops[0]->ops[1];
    if (!input || input->block == loop || ext->op != Op::ZExt || !rhs(ext->ops[0], Op::Add, 1)
        || ext->ops[0]->ops[0] != idx || input_base(hi, ext->ops[0]) != input) return;
    for (Inst* load : {first, second, lo, hi})
        if (load->block != loop) return;
    for (Inst* i : loop->insts) {
        if (i == first || i == second || i == lo || i == hi) continue;
        switch (i->op) {
            case Op::Phi: case Op::Add: case Op::And: case Op::Shr: case Op::Shl:
            case Op::ZExt: case Op::Xor: case Op::Ult: case Op::CondBr: case Op::Const:
                break;
            default: return;
        }
    }
    crc(mid, acc, lo);
    crc(out, mid, hi);

    // Keep at least one original iteration, so all live-outs and the
    // scalar epilogue still come from the original loop. For n >= stride + 2,
    // take another batch only if two bytes remain after it. Compare
    // against n minus a constant to avoid overflow of the index test.
    unsigned stride = 8 * words;
    Block* wide = f.new_block();
    Inst *start = acc->ops[0], *zero = idx->ops[0];
    pre->take_last();
    IRBuilder setup(f, pre);
    Inst* threshold = setup.make(Op::Add, Ty::I32, {n, setup.constant(Ty::I32, -i64(stride) - 1)});
    setup.end(setup.cmp(Op::Uge, n, setup.constant(Ty::I32, stride + 2)), wide, loop);
    wide->preds = {pre, wide};
    IRBuilder ib(f, wide);
    Inst* sum = ib.make(Op::Phi, Ty::I32, {start});
    Inst* pos = ib.make(Op::Phi, Ty::I32, {zero});
    Inst* off = ib.make(Op::ZExt, Ty::I64, {pos});
    Inst* address = ib.make(Op::Add, Ty::I64, {input, off});
    Inst* updated = sum;
    for (unsigned j = 0; j < words; ++j) {
        Inst* word = ib.load(Ty::I64, Ty::I64, ib.offset(address, j * 8));
        word->set_align(alignment);
        updated = ib.make(Op::GOp, Ty::I32, {updated, word});
        updated->imm = i64(GOpKind::IeeeCrc);
    }
    Inst* advance = ib.make(Op::Add, Ty::I32, {pos, ib.constant(Ty::I32, stride)});
    ib.end(ib.cmp(Op::Ult, advance, threshold), wide, loop);
    add_operand(sum, updated);
    add_operand(pos, advance);
    loop->preds.push_back(wide);
    add_operand(acc, updated);
    add_operand(idx, advance);
}

// Materialize a proven CRC initializer in 64-byte chunks. Run before
// code generation so the constant pool is still open. Keep the hardware
// CRC operations for the bulk input. Leave the odd last byte on the
// original lookup path, so the initialized table stays observable.
inline void prepare(const Module& m, Function& f) {
    for (Block* b : f.blocks) {
        Inst* store;
        Inst* base = table(b, store);
        if (!base || b->count_leading(Op::Phi) != 1) continue;
        bool escapes = false;
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* v : i->ops)
                    if (v->block == b) escapes = true;
        if (escapes) continue;
        u32 words[256];
        for (u32 j = 0; j < 256; ++j) {
            u32 v = j;
            for (int bit = 0; bit < 8; ++bit) v = (v >> 1) ^ ((0u - (v & 1)) & 0xedb88320u);
            words[j] = v;
        }
        bulk(f, b, base, 1, true, 4);
        auto init = IRBuilder(f).before_terminator(b->preds[0]);
        Inst* data = init.make(Op::GlobalAddr, Ty::I64);
        set_imm(data, pool_constant(m, f, reinterpret_cast<const u8*>(words), sizeof(words)));
        Inst* iv = b->insts.front();
        auto ib = IRBuilder(f).before(store);
        Inst* off = ib.make(Op::Shl, Ty::I64, {ib.make(Op::ZExt, Ty::I64, {iv}), ib.constant(Ty::I64, 2)});
        Inst* src = ib.make(Op::Add, Ty::I64, {data, off});
        Inst* dst = store->ops[0];
        Inst* chunks[4];
        for (int k = 0; k < 64; k += 16) {
            Inst* v = ib.load(Ty::V128, Ty::V128, ib.offset(src, k));
            v->set_align(1);
            chunks[k / 16] = v;
        }
        for (int k = 0; k < 64; k += 16) ib.store(Ty::V128, ib.offset(dst, k), chunks[k / 16])->set_align(1);
        b->erase_inst(store);
        set_operand(iv->ops[1], 1, IRBuilder(f).entry_const(Ty::I32, 16));
        eliminate_dead_code(f);
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "CRC initializer");
        }
        return;
    }
}

inline void lower(Function& f) {
    bool changed = false;
    usize count = f.blocks.size();
    for (usize k = 0; k < count; ++k) {
        Block* b = f.blocks[k];
        Inst* st;
        Inst* base = table(b, st);
        if (!base) continue;
        materialize(f, b, st);
#ifdef FTL_A64_UNROLL
        bulk(f, b, base, 1, true, 4);
#else
        bulk(f, b, base);
#endif
        changed = true;
    }
    if (changed) {
        eliminate_dead_code(f);
        compute_rpo(f);
        if (verify_enabled()) compute_dominators(f), verify(f), verify_dominance(f, "crc32");
    }
}
} // namespace Ftl::Backend::IeeeCrc
