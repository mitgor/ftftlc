// MIT License, see LICENSE
#pragma once

#include "ir/cfg.h"
#include "ir/passes.h"
#include "ir/util.h"

namespace Ftl::Backend::BitWindow {
using namespace IR;

inline bool right(const Inst* i, Op op, i64 k) {
    return i->op == op && i->ops[1]->is_const(k);
}

// Recover the base and index from a little-endian 32-bit array read.
inline Inst* array(Inst* load, Inst*& index) {
    if (load->op != Op::Load || load->mem != Ty::I32 || load->ty != Ty::I32) return nullptr;
    Inst* addr = load->ops[0];
    if (addr->op != Op::Add || addr->ty != Ty::I64 || !right(addr->ops[1], Op::Shl, 2)) return nullptr;
    Inst* ext = addr->ops[1]->ops[0];
    if (ext->op != Op::ZExt || ext->ops[0]->ty != Ty::I32) return nullptr;
    index = ext->ops[0];
    return addr->ops[0];
}

// For a W-bit load at byte offset p/8, a W-7 bit field always fits.
// The last byte touched is exactly the last byte containing field bits.
// Shorter fields could read beyond a valid word at a page boundary.
inline bool narrow(Function& f, Block* b, Vec<u32>& uses) {
    Inst* branch = b->terminator();
    if (branch->op != Op::CondBr || !right(branch->ops[0], Op::Ugt, 32)) return false;
    Inst* add = branch->ops[0]->ops[0];
    if (add->ty != Ty::I32 || (!right(add, Op::Add, 9) && !right(add, Op::Add, 25))) return false;
    Inst* shift = add->ops[0];
    if (!right(shift, Op::And, 31)) return false;
    Inst* pos = shift->ops[0];
    Block *more = b->succs[0], *join = b->succs[1];
    if (more == join || more == b || join == b || more->preds.size() != 1
        || more->terminator()->op != Op::Br || more->succs[0] != join
        || join->preds.size() != 2 || join->count_leading(Op::Phi) != 1) return false;
    Inst* phi = join->insts[0];
    if (phi->ty != Ty::I32 || join->insts.size() < 2) return false;
    Inst *lo = phi->ops[pred_index(join, b)], *both = phi->ops[pred_index(join, more)];
    if (lo->op != Op::Shr || lo->ops[1] != shift || both->op != Op::Or || both->ops[0] != lo) return false;
    Inst* high = both->ops[1];
    if (high->op != Op::Shl || high->ops[1]->op != Op::Sub
        || !high->ops[1]->ops[0]->is_const(32) || high->ops[1]->ops[1] != shift) return false;
    Inst *index, *next;
    Inst* base = array(lo->ops[0], index);
    if (!base || array(high->ops[0], next) != base || !right(index, Op::Shr, 5) || index->ops[0] != pos
        || !right(next, Op::Add, 1) || next->ops[0] != index) return false;
    Inst* mask = join->insts[1];
    if (!right(mask, Op::And, (1u << add->ops[1]->imm) - 1) || mask->ops[0] != phi) return false;
    if (uses.empty()) count_operand_uses(f, uses);
    if (uses[phi->id] != 1 || lo->ops[0]->block != b || high->ops[0]->block != more) return false;
    // The true arm is removed. Permit only its single plain load and
    // integer operations. No intervening writes or ordered accesses.
    for (Inst* i : more->insts) {
        if (i == high->ops[0] || i->op == Op::Br || i->op == Op::Add || i->op == Op::Sub
            || i->op == Op::Shl || i->op == Op::ZExt || i->op == Op::Or) continue;
        return false;
    }
    for (usize k = b->index_of(lo->ops[0]) + 1; k < b->insts.size(); ++k) {
        Inst* i = b->insts[k];
        if (i != branch && !is_pure(i->op)) return false;
    }
    IRBuilder ib = IRBuilder(f).before(branch);
    Inst* byte = ib.make(Op::Shr, Ty::I32, {pos, ib.constant(Ty::I32, 3)});
    Inst* offset = ib.make(Op::ZExt, Ty::I64, {byte});
    Inst* addr = ib.make(Op::Add, Ty::I64, {base, offset});
    Inst* load = ib.load(Ty::I32, add->ops[1]->is_const(9) ? Ty::I16 : Ty::I32, addr);
    load->set_align(1);
    Inst* lane = ib.make(Op::And, Ty::I32, {pos, ib.constant(Ty::I32, 7)});
    set_operand(mask, 0, ib.make(Op::Shr, Ty::I32, {load, lane}));
    set_operand(branch, 0, ib.constant(Ty::I32, 0));
    return true;
}

// Bound ((x << shift) & mask) + increment with the low zero bits
// included. In particular a byte-aligned 8-bit insert cannot straddle
// the end of a 32-bit word. Use u64 here to avoid wrapping the proof.
inline void lower(Function& f) {
    bool changed = false;
    Vec<u32> uses;
    for (Block* block : f.blocks) {
        if (narrow(f, block, uses)) {
            uses.clear();
            changed = true;
            continue;
        }
        Inst* br = block->terminator();
        if (br->op != Op::CondBr) continue;
        Inst* cmp = br->ops[0];
        if (cmp->op != Op::Ugt || !cmp->ops[1]->is_const()) continue;
        Inst* add = cmp->ops[0];
        if (add->ty != Ty::I32 || add->op != Op::Add || !add->ops[1]->is_const()) continue;
        Inst* mask = add->ops[0];
        if (mask->op != Op::And || !mask->ops[1]->is_const()) continue;
        Inst* shifted = mask->ops[0];
        if (shifted->op != Op::Shl || !shifted->ops[1]->is_const()) continue;
        u32 k = u32(shifted->ops[1]->imm);
        if (k >= 32) continue;
        u32 upper = u32(mask->ops[1]->imm) & (~0u << k);
        if (u64(upper) + u32(add->ops[1]->imm) > u32(cmp->ops[1]->imm)) continue;
        set_operand(br, 0, IRBuilder(f).before(br).constant(Ty::I32, 0));
        changed = true;
    }
    if (changed) {
        fold_constant_branches(f);
        eliminate_dead_code(f);
        compute_rpo(f);
        if (verify_enabled()) compute_dominators(f), verify(f), verify_dominance(f, "bit_window");
    }
}

} // namespace Ftl::Backend::BitWindow
