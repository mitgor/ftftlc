// MIT License, see LICENSE
#pragma once
#include "arch/rgba.h"
#include "ir/passes.h"

namespace Ftl::Backend::ByteReduction {
using namespace IR;
using WordLoops::index_of;
using WordLoops::rhs;

// Recognize state = (state >> 8) ^ table[(state ^ byte) & 255].
// Do not assume a particular polynomial. Prove the entire initialization
// computes a linear function of the index before distributing XOR.
struct Plan {
    CountedLoop c{}, fill{};
    Inst *state = nullptr, *src = nullptr, *store = nullptr;
    static constexpr int width = 8;

    bool match(Block* b) {
        if (!counted_loop(b, c) || c.cmp->op != Op::Ult || c.step != 1 || c.iv->ty != Ty::I32 ||
            c.bound->ty != Ty::I32 || !c.start->is_const(0) || b->count_leading(Op::Phi) != 2 ||
            c.pre->preds.size() != 1)
            return false;
        state = b->insts[b->insts[0] == c.iv ? 1 : 0];
        if (state->ty != Ty::I32) return false;
        Inst* update = state->ops[c.back_idx];
        if (update->op != Op::Xor || !rhs(update->ops[1], Op::Shr, 8) || update->ops[1]->ops[0] != state) return false;
        Inst* lookup = update->ops[0];
        if (lookup->op != Op::Load || lookup->mem != Ty::I32 || lookup->block != b) return false;
        Inst* idx = index_of(lookup->ops[0]);
        if (!idx || !rhs(idx, Op::And, 255) || idx->ops[0]->op != Op::Xor || idx->ops[0]->ops[0] != state) return false;
        Inst* byte = idx->ops[0]->ops[1];
        if (!rhs(byte, Op::And, 255) || byte->ops[0]->op != Op::Shr) return false;
        Inst *word = byte->ops[0]->ops[0], *shift = byte->ops[0]->ops[1];
        if (!rhs(shift, Op::Shl, 3) || !rhs(shift->ops[0], Op::And, 3) || shift->ops[0]->ops[0] != c.iv ||
            word->op != Op::Load || word->mem != Ty::I32 || word->block != b)
            return false;
        Inst* wi = index_of(word->ops[0]);
        if (!wi || !rhs(wi, Op::Shr, 2) || wi->ops[0] != c.iv) return false;
        src = word->ops[0]->ops[0];
        if (src->block == b) return false;
        // The scalar tail executes at least once. Only the two phis carry
        // values across iterations. Exclude all other effects and reads.
        for (Inst* i : b->insts) {
            if (i == state || i == c.iv || i == word || i == lookup || i == b->terminator()) continue;
            switch (i->op) {
            case Op::Const:
            case Op::Add:
            case Op::Xor:
            case Op::ZExt:
            case Op::And:
            case Op::Shl:
            case Op::Shr:
            case Op::Ult:
                break;
            default:
                return false;
            }
        }
        Block* guard = c.pre->preds[0];
        if (guard->preds.size() != 1 || !counted_loop(guard->preds[0], fill, counted_cmps, true, true) ||
            fill.exit != guard || fill.step != 1 || fill.iv->ty != Ty::I32 || !fill.start->is_const(0) ||
            !fill.bound->is_const(256) || fill.body->insts.size() > 96)
            return false;
        for (Block* p : {guard, c.pre})
            for (Inst* i : p->insts)
                if (i != p->terminator() && !is_pure(i->op)) return false;
        Inst* table = lookup->ops[0]->ops[0];
        if (table->block == fill.body) return false;
        for (Inst* i : fill.body->insts) {
            if (i->op == Op::Store) {
                if (store || i->mem != Ty::I32 || index_of(i->ops[0]) != fill.iv || i->ops[0]->ops[0] != table ||
                    i->ops[1]->ty != Ty::I32)
                    return false;
                store = i;
            } else if (i != fill.iv && i != fill.body->terminator() && !is_pure(i->op))
                return false;
        }
        return store != nullptr;
    }

    bool evaluate(Inst* v, u32 x, u32& out, int& budget) const {
        if (--budget < 0 || v->ty != Ty::I32) return false;
        if (v == fill.iv) {
            out = x;
            return true;
        }
        if (v->is_const()) {
            out = u32(v->imm);
            return true;
        }
        if (v->block != fill.body || v->ops.size() != 2) return false;
        u32 a, b;
        if (!evaluate(v->ops[0], x, a, budget) || !evaluate(v->ops[1], x, b, budget)) return false;
        switch (v->op) {
        case Op::Xor:
            out = a ^ b;
            break;
        case Op::And:
            out = a & b;
            break;
        case Op::Sub:
            out = a - b;
            break;
        case Op::Shr:
            if (b >= 32) return false;
            out = a >> b;
            break;
        default:
            return false;
        }
        return true;
    }

    bool lower(const Module& m, Function& f) {
        u32 data[width][256];
        for (u32 j = 0; j < 256; ++j) {
            int budget = 512;
            if (!evaluate(store->ops[1], j, data[0][j], budget)) return false;
            u32 check = 0;
            for (int k = 0; k < 8; ++k)
                if (j & (1u << k)) check ^= data[0][1u << k];
            if (check != data[0][j]) return false;
        }
        // Slice k is the contribution of a single byte followed by k zeros.
        for (int k = 1; k < width; ++k)
            for (int j = 0; j < 256; ++j) {
                u32 v = data[k - 1][j];
                data[k][j] = (v >> 8) ^ data[0][v & 255];
            }
        auto setup = IRBuilder(f).before_terminator(fill.pre);
        Inst* base = setup.make(Op::GlobalAddr, Ty::I64);
        set_imm(base, pool_constant(m, f, reinterpret_cast<const u8*>(data), sizeof(data)));
        auto read = [&](IRBuilder& ir, Inst* index, int k) {
            Inst* off = WordLoops::bytes(ir, index);
            Inst* addr = WordLoops::plus(ir, base, off);
            return ir.load(Ty::I32, Ty::I32, ir.offset(addr, k * 1024));
        };
        // Preserve the complete visible table, even when it overlaps input.
        auto init = IRBuilder(f).before(store);
        set_operand(store, 1, read(init, fill.iv, 0));
        Block* wide = f.new_block();
        c.pre->take_last();
        IRBuilder pre(f, c.pre), loop(f, wide);
        // Only start a slice when more than width bytes remain. The
        // increment cannot wrap, even with UINT32_MAX as the bound.
        Inst* last = pre.make(Op::Add, Ty::I32, {c.bound, pre.constant(Ty::I32, -width)});
        pre.end(pre.cmp(Op::Ugt, c.bound, pre.constant(Ty::I32, width)), wide, c.body);
        wide->preds = {c.pre};
        Inst* index = loop.make(Op::Phi, Ty::I32, {c.start});
        Inst* acc = loop.make(Op::Phi, Ty::I32, {state->ops[c.pre_idx]});
        Inst* p = WordLoops::plus(loop, src, loop.make(Op::ZExt, Ty::I64, {index}));
        Inst* sum = nullptr;
        for (int j = 0; j < width; j += 4) {
            Inst* v = loop.load(Ty::I32, Ty::I32, loop.offset(p, j));
            v->set_align(1);
            if (!j) v = loop.make(Op::Xor, Ty::I32, {v, acc});
            for (int k = 0; k < 4; ++k) {
                Inst* val = k ? loop.make(Op::Shr, Ty::I32, {v, loop.constant(Ty::I32, k * 8)}) : v;
                if (k != 3) val = loop.make(Op::And, Ty::I32, {val, loop.constant(Ty::I32, 255)});
                Inst* part = read(loop, val, width - 1 - j - k);
                sum = sum ? loop.make(Op::Xor, Ty::I32, {sum, part}) : part;
            }
        }
        Inst* next = loop.make(Op::Add, Ty::I32, {index, loop.constant(Ty::I32, width)});
        add_operand(index, next);
        add_operand(acc, sum);
        loop.branch(loop.cmp(Op::Ult, next, last), wide, c.body);
        add_operand(c.iv, next);
        add_operand(state, sum);
        f.cfg_changed();
        compute_rpo(f);
        compute_dominators(f);
        eliminate_dead_code(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "sliced byte reduction");
        }
        return true;
    }
};
inline void lower(const Module& m, Function& f) {
    for (Block* b : f.blocks) {
        Plan p;
        if (p.match(b) && p.lower(m, f)) return;
    }
}
} // namespace Ftl::Backend::ByteReduction
