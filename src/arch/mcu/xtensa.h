// MIT License, see LICENSE
#pragma once
#include "arch/a64/bit_window.h"

namespace Ftl::Backend::MCU {
using namespace IR;

// Recognize a bounded common-prefix scan. There are exactly two byte
// reads in each iteration and a single observable result, the number
// of equal bytes. The last iteration can leave by either length guard.
struct ByteScan {
    Block *head, *step, *latch, *different, *done, *join;
    Inst *left, *right, *start, *end, *cap, *result;

    bool removed(Block *b) const {
        return b == head || b == step || b == latch || b == different || b == done;
    }

    bool match(Function &f, Block *b) {
        head = b;
        if (b->preds.size() != 2 || b->count_leading(Op::Phi) != 1 ||
            b->terminator()->op != Op::CondBr) return false;
        Inst *k = b->insts[0], *ne = b->terminator()->ops[0];
        if (k->ty != Ty::I32 || !k->ops[0]->is_const(0) || ne->op != Op::Ne) return false;
        different = b->succs[0];
        step = b->succs[1];
        if (step->preds.size() != 1 || step->terminator()->op != Op::CondBr ||
            different->preds.size() != 1 || different->terminator()->op != Op::Br) return false;
        latch = step->succs[0];
        done = step->succs[1];
        if (latch != b->preds[1] || latch->preds.size() != 1 || latch->terminator()->op != Op::CondBr ||
            latch->succs[0] != b || latch->succs[1] != done || done->preds.size() != 2 ||
            done->terminator()->op != Op::Br) return false;
        join = done->succs[0];
        if (different->succs[0] != join || join->preds.size() != 2 || join->count_leading(Op::Phi) != 1 ||
            removed(join) || removed(b->preds[0])) return false;
        Inst *inc = k->ops[1], *test = step->terminator()->ops[0], *limit = latch->terminator()->ops[0];
        if (!BitWindow::right(inc, Op::Add, 1) || inc->ops[0] != k || test->op != Op::Ult || test->ops[0] != inc ||
            limit->op != Op::Ult || limit->ops[0]->op != Op::Add || limit->ops[0]->ops[1] != inc) return false;
        start = limit->ops[0]->ops[0];
        end = limit->ops[1];
        cap = test->ops[1];
        if (start->ty != Ty::I32 || end->ty != Ty::I32 || !cap->is_const() || cap->imm < 2 || cap->imm > 32767) return false;
        // The two bound exits can retain a redundant merge of the
        // same increment. No other loop-carried state is allowed.
        Inst *length = inc;
        if (done->count_leading(Op::Phi)) {
            length = done->insts[0];
            if (length->ops[0] != inc || length->ops[1] != inc) return false;
        }
        result = join->insts[0];
        for (usize j = 0; j < 2; ++j)
            if (result->ops[j] != (join->preds[j] == done ? length : k)) return false;
        auto origin = [&](Inst *load) -> Inst * {
            if (load->block != b || load->op != Op::Load || load->mem != Ty::I8 ||
                load->ty != Ty::I32 || load->mem_signed) return nullptr;
            Inst *a = load->ops[0];
            if (a->op != Op::Add || a->ty != Ty::I64 || a->ops[1]->op != Op::ZExt ||
                a->ops[1]->ops[0] != k) return nullptr;
            return a->ops[0];
        };
        left = origin(ne->ops[0]);
        right = origin(ne->ops[1]);
        if (!left || !right) return false;
        for (Inst *v : {left, right, start, end})
            if (!v->is_const() && removed(v->block)) return false;
        for (Inst *i : insts_of(f)) {
            if (removed(i->block)) {
                if (i == k || i == length || i == ne->ops[0] || i == ne->ops[1]) continue;
                switch (i->op) {
                case Op::Const: case Op::ZExt: case Op::Add: case Op::Ne:
                case Op::Ult: case Op::Br: case Op::CondBr: break;
                default: return false;
                }
            } else if (i != result) {
                for (Inst *v : i->ops)
                    if (!v->is_const() && removed(v->block)) return false;
            }
        }
        return true;
    }
};

// Some paired tables are affine in a reversed suffix of the key.
// Search for the shortest prefix table and prove every reconstructed
// u16 exactly, including the high nibble that determines the shift.
inline unsigned factor_pairs(Vec<u16> &rows) {
    for (unsigned bits = 1; (1u << bits) < rows.size(); ++bits) {
        unsigned size = 1u << bits;
        if (rows.size() > size * 256) continue;
        bool ok = true;
        for (usize j = 0; j < rows.size(); ++j) {
            unsigned base = rows[j & (size - 1)], width = base >> 12;
            unsigned suffix = 0;
            for (unsigned k = 0; k < 8; ++k)
                suffix = (suffix << 1) | ((j >> (bits + k)) & 1);
            if (width > 8 + bits || base + (suffix >> (8 + bits - width)) != rows[j]) {
                ok = false;
                break;
            }
        }
        if (ok) {
            rows.resize(size);
            return bits;
        }
    }
    return 0;
}

} // namespace Ftl::Backend::MCU
