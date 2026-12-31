// MIT License, see LICENSE
#pragma once

#include "ir/cfg.h"
#include "ir/passes.h"
#include "ir/util.h"

namespace Ftl::Backend::SelectTable {
using namespace IR;

// Two parallel chains with the same predicates:
//   p = select(test, p + constant, p)
//   y = select(test, expression, y)
// Require all tests and expressions to be functions of a single masked
// input. A complete truth table then gives (delta, y) independently of p.
// This trades space and a data-dependent load for shorter dependency chains.
struct Evaluator {
    Inst* key;
    u32 input;
    int budget;
    bool ok;
    u32 eval(Inst* v) {
        if (!ok || --budget < 0 || v->ty != Ty::I32) {
            ok = false;
            return 0;
        }
        if (v == key) return input;
        if (v->op == Op::Const) return u32(v->imm);
        if (v->op == Op::GOp && v->imm == i64(GOpKind::BitReverse)) {
            u32 x = eval(v->ops[0]), reversed = 0;
            for (int j = 0; j < 32; ++j) reversed = reversed << 1 | ((x >> j) & 1);
            return reversed;
        }
        if (v->ops.size() == 2 && v->op != Op::Phi) {
            u32 a = eval(v->ops[0]), b = eval(v->ops[1]);
            switch (v->op) {
                case Op::Or: return a | b;
                case Op::And: return a & b;
                case Op::Xor: return a ^ b;
                case Op::Add: return a + b;
                case Op::Sub: return a - b;
                case Op::Shl: if (b < 32) return a << b; break;
                case Op::Shr: if (b < 32) return a >> b; break;
                case Op::Ult: return a < b;
                case Op::Ule: return a <= b;
                case Op::Ugt: return a > b;
                case Op::Uge: return a >= b;
                case Op::Eq: return a == b;
                case Op::Ne: return a != b;
                default: break;
            }
        }
        ok = false;
        return 0;
    }
};

inline bool build(Function& f, Inst* key, Inst* p, Inst* y, Vec<u16>& table) {
    Inst *cursor = p, *value = y;
    Inst *tests[8], *values[8];
    u32 offsets[8];
    int depth = 0;
    while (depth < 8 && cursor->op == Op::Select && value->op == Op::Select) {
        Inst* add = cursor->ops[1];
        if (cursor->ops[0] != value->ops[0] || add->op != Op::Add || !add->ops[1]->is_const()
            || add->ops[0] != cursor->ops[2] || add->ty != Ty::I32) return false;
        tests[depth] = cursor->ops[0];
        values[depth] = value->ops[1];
        offsets[depth++] = u32(add->ops[1]->imm);
        cursor = cursor->ops[2];
        value = value->ops[2];
    }
    if (depth < 4 || !value->is_const() || cursor->ty != Ty::I32) return false;
    u32 size = u32(key->ops[1]->imm) + 1;
    Vec<u16> rows;
    rows.reserve(size);
    for (u32 j = 0; j < size; ++j) {
        Evaluator ev{key, j, 256, true};
        u32 delta = 0, result = u32(value->imm);
        for (int k = depth - 1; k >= 0; --k) {
            u32 test = ev.eval(tests[k]), v = ev.eval(values[k]);
            if (!ev.ok) return false;
            if (test) delta += offsets[k], result = v;
        }
        if (delta > 15 || result > 4095) return false;
        rows.push_back(u16((delta << 12) | result));
    }
    IRBuilder ib = IRBuilder(f).before(p);
    Inst* pair = ib.make(Op::GOp, Ty::I32, {key});
    pair->imm = i64(GOpKind::SelectTable);
    Inst* delta = ib.make(Op::Shr, Ty::I32, {pair, ib.constant(Ty::I32, 12)});
    set_form(p, Op::Add, {cursor, delta});
    p->drop_ub_flags();
    set_form(y, Op::And, {pair, ib.constant(Ty::I32, 4095)});
    y->drop_ub_flags();
    table = std::move(rows);
    return true;
}

inline void lower(Function& f, Vec<u16>& table) {
    // Limit both compile-time work and footprint to one small table per
    // function. Only consider adjacent selects inside loops.
    compute_rpo(f);
    int attempts = 0;
    bool analyzed = false;
    for (Block* b : f.blocks) {
        if (b->insts.size() < 16) continue;
        for (usize k = b->insts.size() - 1; k > 0; --k) {
            Inst *p = b->insts[k-1], *y = b->insts[k];
            if (p->op != Op::Select || y->op != Op::Select || p->ty != Ty::I32 || y->ty != Ty::I32
                || p->ops[0] != y->ops[0] || p->ops[2]->op != Op::Select) continue;
            if (!analyzed) {
                analyzed = true;
                compute_dominators(f);
                compute_loop_depth(f);
            }
            if (b->loop_depth <= 0) continue;
            if (++attempts > 8) return;
            for (usize j = k-1; j > 0 && k-j <= 80; --j) {
                Inst* key = b->insts[j-1];
                if (key->op != Op::And || key->ty != Ty::I32 || !key->ops[1]->is_const()) continue;
                i64 mask = key->ops[1]->imm;
                if (mask < 15 || mask > 511 || (mask & (mask+1))) continue;
                if (build(f, key, p, y, table)) {
                    eliminate_dead_code(f);
                    if (verify_enabled()) verify(f), verify_dominance(f, "select_table");
                    return;
                }
            }
        }
    }
}
} // namespace Ftl::Backend::SelectTable
