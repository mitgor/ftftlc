// MIT License, see LICENSE
#pragma once

#include "arch/word_loops.h"
#include "ir/passes.h"

namespace Ftl::Backend::ByteTables {
using namespace IR;
using WordLoops::rhs;

inline bool byte(Inst* v) { return v->op == Op::Load && v->ty == Ty::I32 && v->mem == Ty::I8 && !v->mem_signed; }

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
    if (load->op != Op::Load || load->mem != Ty::I32 || load->ty != Ty::I32 || mask->op != Op::Shl ||
        !mask->ops[0]->is_const(1) || !rhs(mask->ops[1], Op::And, 31))
        return nullptr;
    Inst* key = mask->ops[1]->ops[0];
    Inst* idx = WordLoops::index_of(load->ops[0]);
    if (!byte(key) || !idx || !rhs(idx, Op::Shr, 5) || idx->ops[0] != key) return nullptr;
    Inst* base = load->ops[0]->ops[0];
    if (base->op != Op::GlobalAddr || usize(base->imm) >= m.written_globals.size() || m.written_globals[base->imm])
        return nullptr;
    const Global& gl = m.globals[base->imm];
    if (gl.tls || !gl.relocs.empty() || gl.zero || gl.data.size() < 32 || gl.size < 32) return nullptr;
    u8 table[256];
    for (int k = 0; k < 256; ++k) table[k] = (gl.data[k / 8] >> (k & 7)) & 1;
    auto ib = IRBuilder(f).before(test);
    return lookup(m, f, ib, key, table);
}

// Four independent weighted byte lookups replace four serial polynomial
// updates. Only use this when each contribution fits in one unsigned word.
inline void group(const Module& m, Function& f, const CountedLoop& c, Inst* x, Inst* acc, i64 factor, const u8* map) {
    if (c.pre->terminator()->op != Op::Br || c.body->in_handler || c.cmp->op != Op::Ult || c.step != 1 ||
        c.iv->ty != Ty::I32 || factor < 2 || factor > 255)
        return;
    Inst* addr = x->ops[0];
    if (addr->op != Op::Add || addr->ty != Ty::I64 || addr->ops[0]->block == c.body || addr->ops[1]->op != Op::ZExt ||
        addr->ops[1]->ops[0] != c.iv)
        return;
    for (Inst* i : c.body->insts) {
        if (i == x || i == acc || i == c.iv || i == c.body->terminator()) continue;
        switch (i->op) {
        case Op::Const:
        case Op::ZExt:
        case Op::Add:
        case Op::Mul:
        case Op::Ule:
        case Op::Ult:
        case Op::Select:
            break;
        default:
            return;
        }
    }
    Block* wide = f.new_block();
    c.pre->take_last();
    IRBuilder init(f, c.pre), vb(f, wide);
    Inst* four = init.constant(Ty::I32, 4);
    Inst* remaining = init.make(Op::Sub, Ty::I32, {c.bound, c.start});
    Inst* safe = init.make(Op::And, Ty::I32, {init.cmp(Op::Ugt, c.bound, c.start), init.cmp(Op::Ugt, remaining, four)});
    Inst* last = init.make(Op::Sub, Ty::I32, {c.bound, four});
    init.end(safe, wide, c.body);
    wide->preds = {c.pre, wide};
    Inst* pos = vb.make(Op::Phi, Ty::I32, {c.start});
    Inst* sum = vb.make(Op::Phi, Ty::I64, {acc->ops[c.pre_idx]});
    Inst* p = WordLoops::plus(vb, addr->ops[0], vb.make(Op::ZExt, Ty::I64, {pos}));
    Inst* terms[4];
    i64 power = 1;
    for (int j = 3; j >= 0; --j, power *= factor) {
        u32 table[256];
        for (int k = 0; k < 256; ++k) table[k] = u32(map[k] * power);
        Inst* base = vb.make(Op::GlobalAddr, Ty::I64);
        set_imm(base, pool_constant(m, f, reinterpret_cast<const u8*>(table), sizeof(table)));
        Inst* ch = vb.load(Ty::I32, Ty::I8, vb.offset(p, j));
        Inst* at = WordLoops::plus(vb, base, WordLoops::bytes(vb, ch));
        Inst* value = vb.load(Ty::I32, Ty::I32, at);
        value->set_align(1);
        terms[j] = vb.make(Op::ZExt, Ty::I64, {value});
    }
    auto add = [&](Inst* a, Inst* b) { return vb.make(Op::Add, Ty::I64, {a, b}); };
    Inst* product = vb.make(Op::Mul, Ty::I64, {sum, vb.constant(Ty::I64, power)});
    Inst* total = add(product, add(add(terms[0], terms[1]), add(terms[2], terms[3])));
    Inst* next = vb.make(Op::Add, Ty::I32, {pos, four});
    add_operand(pos, next);
    add_operand(sum, total);
    vb.end(vb.cmp(Op::Ult, next, last), wide, c.body);
    // Always retain one scalar iteration to define every original exit.
    c.body->preds.push_back(wide);
    add_operand(c.iv, next);
    add_operand(acc, total);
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
    if (!byte(x) || x->block != b || cmp->op != Op::Ule || !cmp->ops[1]->is_const() || shift->op != Op::Add ||
        shift->ops[0] != x || !shift->ops[1]->is_const())
        return false;
    Inst* bias = cmp->ops[0];
    if (bias->op != Op::Add || bias->ops[0] != x || !bias->ops[1]->is_const()) return false;
    u8 table[256];
    for (u32 k = 0; k < 256; ++k) {
        u32 v = k + (k + u32(bias->ops[1]->imm) <= u32(cmp->ops[1]->imm) ? u32(shift->ops[1]->imm) : 0);
        if (v > 255) return false;
        table[k] = u8(v);
    }
    if constexpr (target_os_windows) group(m, f, c, x, acc, mul->ops[1]->imm, table);
    auto ib = IRBuilder(f).before(sel);
    Replacer repl(f);
    repl.set(sel, lookup(m, f, ib, x, table));
    repl.apply(f);
    return true;
}

// Merge a low/high split when the output index is even (so +1 cannot
// wrap) and there is no intervening access. Both targets are little endian.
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
            i->ops[0]->ops[0] == low->ops[0]->ops[0] && rhs(v, Op::Shr, 32) && v->ops[0] == low->ops[1]->ops[0] &&
            v->ty == Ty::I64) {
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
    auto blocks = f.blocks;
    for (Block* b : blocks) {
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
    if (changed) {
        if (blocks.size() != f.blocks.size()) {
            f.cfg_changed();
            compute_rpo(f);
            compute_dominators(f);
            if (verify_enabled()) {
                verify(f);
                verify_dominance(f, "grouped polynomial");
            }
        }
        eliminate_dead_code(f);
    }
}
} // namespace Ftl::Backend::ByteTables
