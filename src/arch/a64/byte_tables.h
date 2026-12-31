// MIT License, see LICENSE
#pragma once

#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::ByteTables {
using namespace IR;
using WordLoops::rhs;

inline bool byte(Inst* v) {
    return v->op == Op::Load && v->ty == Ty::I32 && v->mem == Ty::I8 && !v->mem_signed;
}

inline Inst* lookup(const Module& m, Function& f, IRBuilder& ib, Inst* key, const u8* data) {
    Inst* base = ib.make(Op::GlobalAddr, Ty::I64);
    set_imm(base, pool_constant(m, f, data, 256));
    Inst* addr = ib.make(Op::Add, Ty::I64, {base, ib.make(Op::ZExt, Ty::I64, {key})});
    return ib.load(Ty::I32, Ty::I8, addr);
}

// Replace (bits[x >> 5] & (1u << (x & 31))) != 0 with a pooled
// byte predicate. Only the boolean result is interchangeable.
inline Inst* bitmap(const Module& m, Function& f, Inst* test) {
    if (!rhs(test, Op::Ne, 0) || test->ops[0]->op != Op::And) return nullptr;
    Inst *load = test->ops[0]->ops[0], *mask = test->ops[0]->ops[1];
    if (load->op != Op::Load || load->mem != Ty::I32 || load->ty != Ty::I32 ||
        mask->op != Op::Shl || !mask->ops[0]->is_const(1) || !rhs(mask->ops[1], Op::And, 31)) return nullptr;
    Inst* key = mask->ops[1]->ops[0];
    Inst* idx = WordLoops::index_of(load->ops[0]);
    if (!byte(key) || !idx || !rhs(idx, Op::Shr, 5) || idx->ops[0] != key) return nullptr;
    Inst* base = load->ops[0]->ops[0];
    if (base->op != Op::GlobalAddr || usize(base->imm) >= m.written_globals.size() || m.written_globals[base->imm]) return nullptr;
    const Global& gl = m.globals[base->imm];
    if (gl.tls || !gl.relocs.empty() || gl.zero || gl.data.size() < 32 || gl.size < 32) return nullptr;
    u8 table[256];
    for (int k = 0; k < 256; ++k) table[k] = (gl.data[k / 8] >> (k & 7)) & 1;
    auto ib = IRBuilder(f).before(test);
    return lookup(m, f, ib, key, table);
}

// Byte range translation feeding a polynomial recurrence. The lookup
// returns exactly the same zero-extended value for all 256 inputs.
inline bool translate(const Module& m, Function& f, Block* b) {
    CountedLoop c;
    if (!counted_loop(b, c) || b->count_leading(Op::Phi) != 2) return false;
    Inst* acc = b->insts[b->insts[0] == c.iv ? 1 : 0];
    Inst* add = acc->ops[c.back_idx];
    if (acc->ty != Ty::I64 || add->op != Op::Add || add->block != b) return false;
    Inst *mul = add->ops[0], *ext = add->ops[1];
    if (mul->op != Op::Mul || mul->ops[0] != acc || !mul->ops[1]->is_const() || ext->op != Op::ZExt) return false;
    Inst* sel = ext->ops[0];
    if (sel->op != Op::Select || sel->ty != Ty::I32 || sel->block != b) return false;
    Inst *cmp = sel->ops[0], *shift = sel->ops[1], *x = sel->ops[2];
    if (!byte(x) || x->block != b || cmp->op != Op::Ule || !cmp->ops[1]->is_const() ||
        shift->op != Op::Add || shift->ops[0] != x || !shift->ops[1]->is_const()) return false;
    Inst* bias = cmp->ops[0];
    if (bias->op != Op::Add || bias->ops[0] != x || !bias->ops[1]->is_const()) return false;
    u8 table[256];
    for (u32 k = 0; k < 256; ++k) {
        u32 v = k + (k + u32(bias->ops[1]->imm) <= u32(cmp->ops[1]->imm) ? u32(shift->ops[1]->imm) : 0);
        if (v > 255) return false;
        table[k] = u8(v);
    }
    auto ib = IRBuilder(f).before(sel);
    Replacer repl(f);
    repl.set(sel, lookup(m, f, ib, x, table));
    repl.apply(f);
    return true;
}

// Merge a low/high split when the output index is even (so +1 cannot
// wrap) and there is no intervening access. AArch64 here is little endian.
inline bool combine_halves(Block* b) {
    Inst* low = nullptr;
    for (Inst* i : b->insts) {
        if (is_pure(i->op)) continue;
        if (i->op != Op::Store || i->mem != Ty::I32 || i->ops[1]->op != Op::Trunc) {
            low = nullptr;
            continue;
        }
        Inst* idx = WordLoops::index_of(i->ops[0]);
        Inst* v = i->ops[1]->ops[0];
        if (low && idx && rhs(idx, Op::Add, 1) && WordLoops::index_of(low->ops[0]) == idx->ops[0] &&
            i->ops[0]->ops[0] == low->ops[0]->ops[0] && rhs(v, Op::Shr, 32) &&
            v->ops[0] == low->ops[1]->ops[0] && v->ty == Ty::I64) {
            low->mem = Ty::I64;
            low->tbaa = 0;
            set_operand(low, 1, v->ops[0]);
            b->erase_inst(i);
            return true;
        }
        low = idx && rhs(idx, Op::Shl, 1) ? i : nullptr;
    }
    return false;
}

inline void lower(const Module& m, Function& f) {
    bool changed = false;
    for (Block* b : f.blocks) {
        if (b->terminator()->op != Op::CondBr) continue;
        Inst* test = b->terminator()->ops[0];
        if (Inst* member = test->block == b ? bitmap(m, f, test) : nullptr) {
            set_operand(b->terminator(), 0, member);
            changed = true;
        }
        if (translate(m, f, b)) {
            combine_halves(b->succs[1]);
            changed = true;
        }
    }
    if (changed) eliminate_dead_code(f);
}
} // namespace Ftl::Backend::ByteTables
