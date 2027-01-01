// MIT License, see LICENSE
#pragma once
#include "ir/cfg.h"
#include "ir/neon_vops.h"

namespace Ftl::Backend::LaneMask {
using namespace IR;

// Pack independent eight-lane integer updates ending in a bit-mask reduction.
// Only accept contiguous, disjoint fields relative to one object. No alias
// speculation, no memory widening past the eight elements.
struct Plan {
    Block* b;
    Inst *iv = nullptr, *acc = nullptr, *result = nullptr, *bit = nullptr;
    struct Access {
        Inst* inst;
        Inst* base;
        Inst* obj;
        i64 offset;
        int width;
    };
    Vec<Access> accesses;
    Vec<Inst*> expressions;

    bool address(Inst* i) {
        int width = i->mem == Ty::I64 ? 8 : 4;
        if (width == 4 && i->mem != Ty::I32) return false;
        Inst* p = i->ops[0];
        if (p->op != Op::Add || p->ty != Ty::I64) return false;
        Inst* idx = p->ops[1];
        if (idx->op != Op::Shl || idx->ty != Ty::I64 || idx->ops[0] != iv || !idx->ops[1]->is_const(width == 8 ? 3 : 2))
            return false;
        Inst* base = p->ops[0];
        if (base->block == b) return false;
        Inst* obj = base;
        i64 off = 0;
        if (base->op == Op::Add && base->ops[1]->is_const()) {
            off = base->ops[1]->imm;
            obj = base->ops[0];
        }
        if (off < 0 || off > INT32_MAX) return false;
        for (auto a : accesses) {
            if (obj != a.obj) {
                if ((obj->op == Op::Alloca && a.obj->op == Op::Arg) || (obj->op == Op::Arg && a.obj->op == Op::Alloca))
                    continue;
                return false;
            }
            if (off >= a.offset + 8 * a.width || a.offset >= off + 8 * width) continue;
            if (off != a.offset || width != a.width || i->op != Op::Store || a.inst->op != Op::Load) return false;
        }
        accesses.push_back({i, base, obj, off, width});
        return true;
    }

    bool expr(Inst* i) {
        if (i->ty != Ty::I64 && i->ty != Ty::I32) return false;
        if (i->is_const()) return true;
        if (contains(expressions, i)) return true;
        if (i->block != b) return false;
        switch (i->op) {
        case Op::Load:
            if ((i->mem != i->ty && !(i->mem == Ty::I32 && i->ty == Ty::I64)) || i->mem_signed) return false;
            break;
        case Op::Trunc:
            if (i->ops[0]->is_const() || i->ty != Ty::I32 || i->ops[0]->ty != Ty::I64 || !expr(i->ops[0])) return false;
            break;
        case Op::Shl:
        case Op::Shr:
            if (i->ops[0]->ty != i->ty || !expr(i->ops[0])) return false;
            if (!i->ops[1]->is_const()) {
                // USHL consumes only the low byte. Prove shift counts are in [0,31].
                Inst* count = i->ops[1];
                if (i->op != Op::Shr || i->ty != Ty::I32 || count->ty != Ty::I32 || count->op != Op::Trunc ||
                    count->ops[0]->op != Op::Shr || !count->ops[0]->ops[1]->is_const() ||
                    count->ops[0]->ops[1]->imm < 59 || !expr(count))
                    return false;
            } else if (i->ops[1]->imm <= 0 || i->ops[1]->imm >= (i->ty == Ty::I32 ? 32 : 64))
                return false;
            break;
        case Op::Sub:
        case Op::Or:
        case Op::And:
        case Op::Xor:
            for (Inst* v : i->ops) {
                if (v->ty != i->ty) return false;
                if (!expr(v)) return false;
            }
            break;
        default:
            return false;
        }
        expressions.push_back(i);
        return true;
    }

    bool match(Function& f) {
        if (b->in_handler || b->preds.size() != 2 || b->succs.size() != 2 || b->succs[0] != b || b->succs[1] == b ||
            b->terminator()->op != Op::CondBr || b->count_leading(Op::Phi) != 2 || b->insts.size() > 100)
            return false;
        Inst* cmp = b->terminator()->ops[0];
        if (cmp->op != Op::Slt || !cmp->ops[1]->is_const(8)) return false;
        Inst* next = cmp->ops[0];
        if (next->op != Op::Add || !next->ops[1]->is_const(1) || next->ty != Ty::I64) return false;
        iv = next->ops[0];
        if (iv->op != Op::Phi || iv->block != b || iv->ty != Ty::I64) return false;
        usize back = pred_index(b, b);
        acc = b->insts[b->insts[0] == iv ? 1 : 0];
        if (back >= 2 || acc->ty != Ty::I64 || !iv->ops[1 - back]->is_const(0) || iv->ops[back] != next ||
            !acc->ops[1 - back]->is_const(0))
            return false;
        result = acc->ops[back];
        if (result->op != Op::Or || result->ops[0] != acc) return false;
        Inst* sh = result->ops[1];
        if (sh->op != Op::Shl || sh->ty != Ty::I64 || sh->ops[1] != iv || sh->ops[0]->op != Op::ZExt) return false;
        bit = sh->ops[0]->ops[0];
        if (bit->ty != Ty::I32 || bit->op != Op::And || !bit->ops[1]->is_const(1) || !expr(bit)) return false;
        bool stores = false;
        for (Inst* i : b->insts) {
            switch (i->op) {
            case Op::Load:
                if (stores || !address(i)) return false;
                break;
            case Op::Store:
                if (i->ops[1]->is_const() || !address(i) || i->ops[1]->ty != i->mem || !expr(i->ops[1])) return false;
                stores = true;
                break;
            case Op::Const:
            case Op::Phi:
            case Op::Shl:
            case Op::Shr:
            case Op::Trunc:
            case Op::Add:
            case Op::Sub:
            case Op::And:
            case Op::Or:
            case Op::Xor:
            case Op::ZExt:
            case Op::Slt:
            case Op::CondBr:
                break;
            default:
                return false;
            }
        }
        if (!stores) return false;
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b && o != result) return false;
        return true;
    }

    void emit(const Module& m, Function& f) {
        IRBuilder ib(f, b);
        Block* exit = b->succs[1];
        remove_pred(b, b);
        // Constants are normally hoisted, but preserve local ones as well.
        Vec<Inst*> constants;
        for (Inst* i : b->insts)
            if (i->is_const()) constants.push_back(i);
        b->insts.clear();
        for (Inst* i : constants)
            b->append(i);
        Inst* sum = nullptr;
        // A single literal table keeps large word constants out of the
        // scalar register set across the surrounding loop and its calls.
        Vec<u32> words = {1, 2, 4, 8, 16, 32, 64, 128};
        Inst* table = ib.make(Op::GlobalAddr, Ty::I64);
        auto load_words = [&](usize at) {
            Inst* v = ib.load(Ty::V128, Ty::V128, ib.offset(table, at * 4));
            v->set_align(1);
            return v;
        };
        ValueMap masks(f.next_id);
        auto broadcast = [&](Inst* u) {
            if (u->ty == Ty::I32 && u32(u->imm) > 65535 && u32(~u->imm) > 65535) {
                if (Inst* v = masks.find(u)) return v;
                Inst* v = load_words(words.size());
                for (int j = 0; j < 4; ++j) words.push_back(u32(u->imm));
                masks.set(u, v);
                return v;
            }
            Inst* v = ib.make(Op::Splat, Ty::V128, {u});
            v->mem = u->ty;
            return v;
        };
        // Each group uses one .4S vector per word and two .2D vectors
        // per doubleword. UZP1 concatenates their low halves on little-endian A64.
        for (int group : {0, 4}) {
            ValueMap a(f.next_id), z(f.next_id);
            auto vec = [&](Inst* x, Inst* y, i64 enc) {
                Inst* v = y ? ib.make(Op::VOp, Ty::V128, {x, y}) : ib.make(Op::VOp, Ty::V128, {x});
                v->imm = enc;
                return v;
            };
            for (auto access : accesses)
                if (access.inst->op == Op::Load) {
                    auto load = [&](int lane) {
                        Inst* v = ib.load(Ty::V128, Ty::V128, ib.offset(access.base, access.width * lane));
                        v->set_align(1);
                        return v;
                    };
                    Inst* lo = load(group);
                    if (access.width == 4 && access.inst->ty == Ty::I64) {
                        a.set(access.inst, vec(lo, nullptr, x86_vop_pmovx_xmm(false, 5)));
                        z.set(access.inst, vec(lo, nullptr, neon_vop_extend_high(true, 2)));
                    } else
                        a.set(access.inst, lo);
                    if (access.width == 8) z.set(access.inst, load(group + 2));
                }
            for (Inst* i : expressions) {
                if (i->op == Op::Load) continue;
                Inst* x = i->ops[0];
                if (i->op == Op::Trunc) {
                    // Pack the word containing the field before shifting.
                    // A low-word extract is valid only when the mask excludes
                    // every bit that could come from the upper word.
                    Inst* r = x;
                    u64 mask = 0xffffffffu;
                    if (x->op == Op::And && x->ops[1]->is_const()) {
                        r = x->ops[0];
                        mask &= u64(x->ops[1]->imm);
                    }
                    if (r->op == Op::Shr && !r->ops[0]->is_const() && r->ops[1]->is_const()) {
                        const int n = int(r->ops[1]->imm);
                        if (n > 0 && n < 64 && (n >= 32 || (mask >> (32 - n)) == 0)) {
                            Inst* src = r->ops[0];
                            Inst* v = vec(a.get(src), z.get(src), neon_vop_permute(2, n >= 32 ? 5 : 1));
                            if (n & 31) {
                                v = ib.make(Op::Shr, Ty::V128, {v, ib.constant(Ty::I32, n & 31)});
                                v->mem = Ty::I32;
                            }
                            if (mask != 0xffffffffu) {
                                Inst* keep = ib.make(Op::Splat, Ty::V128, {ib.constant(Ty::I32, mask)});
                                keep->mem = Ty::I32;
                                v = ib.make(Op::And, Ty::V128, {v, keep});
                                v->mem = Ty::I32;
                            }
                            a.set(i, v);
                            continue;
                        }
                    }
                    a.set(i, vec(a.get(x), z.get(x), neon_vop_even_lanes(2)));
                    continue;
                }
                Inst* y = i->ops[1];
                for (int k = 0; k < (i->ty == Ty::I64 ? 2 : 1); ++k) {
                    ValueMap& map = k ? z : a;
                    auto operand = [&](Inst* u) {
                        Inst* v = map.get(u);
                        if (u->is_const() && v == u) {
                            v = broadcast(u);
                            a.set(u, v);
                            z.set(u, v);
                        }
                        return v;
                    };
                    bool shift = i->op == Op::Shl || i->op == Op::Shr;
                    Inst* left = operand(x);
                    Inst* right = shift && y->is_const() ? y : operand(y);
                    Inst* v;
                    if (shift && !y->is_const())
                        v = vec(left, right, neon_vop_shift(false, true, 2));
                    else {
                        v = ib.make(i->op, Ty::V128, {left, right});
                        v->mem = i->ty;
                    }
                    map.set(i, v);
                }
            }
            for (auto access : accesses)
                if (access.inst->op == Op::Store) {
                    Inst* x = access.inst->ops[1];
                    auto store = [&](int lane, Inst* v) {
                        ib.store(Ty::V128, ib.offset(access.base, access.width * lane), v)->set_align(1);
                    };
                    store(group, a.get(x));
                    if (access.width == 8) store(group + 2, z.get(x));
                }
            // Shift each one-bit result into a distinct position. The OR of
            // both groups can be summed without carries between lanes.
            Inst* scale = load_words(group);
            Inst* part = vec(a.get(bit), scale, neon_vop(false, 2, 19));
            if (sum) {
                sum = ib.make(Op::Or, Ty::V128, {sum, part});
                sum->mem = Ty::I32;
            } else
                sum = part;
        }
        set_imm(table, pool_constant(m, f, reinterpret_cast<const u8*>(words.data()), u32(words.size() * 4)));
        Inst* reduced = ib.make(Op::VOp, Ty::V128, {sum});
        reduced->imm = neon_sum_words;
        Inst* mask = ib.make(Op::VToInt, Ty::I32, {reduced});
        mask->imm = i64(VToIntKind::Low32);
        Inst* out = ib.make(Op::ZExt, Ty::I64, {mask});
        ib.end(nullptr, exit);
        for (Inst* i : insts_of(f))
            for (Inst*& o : i->ops)
                if (o == result) {
                    o = out;
                    touch(i);
                }
    }
};
// A bitset membership test of a bounded field can index the shifted
// bitmap directly, even when the original subtract would underflow.
inline void bounded_tests(Function& f) {
    Vec<Inst*> candidates;
    for (Inst* i : insts_of(f))
        if (i->op == Op::And) candidates.push_back(i);
    bool changed = false;
    for (Inst* i : candidates) {
        if (i->op != Op::And || i->ty != Ty::I64 || !i->ops[1]->is_const(1)) continue;
        Inst* q = i->ops[0];
        if (q->op != Op::Shr || q->ty != Ty::I64 || !q->ops[0]->is_const() || q->ops[0]->imm < 0) continue;
        Inst* sel = q->ops[1];
        if (sel->op != Op::Select || !sel->ops[2]->is_const(63)) continue;
        Inst *cmp = sel->ops[0], *x = sel->ops[1];
        if (cmp->op != Op::Ult || cmp->ops[0] != x || !cmp->ops[1]->is_const(64)) continue;
        int offset = 0;
        if (x->op == Op::ZExt && x->ops[0]->ty == Ty::I32 && x->ops[0]->op == Op::Add) {
            Inst* a = x->ops[0];
            if (!a->ops[1]->is_const() || a->ops[1]->imm >= 0 || a->ops[1]->imm < -63 || a->ops[0]->op != Op::Trunc)
                continue;
            offset = int(-a->ops[1]->imm);
            x = a->ops[0]->ops[0];
        }
        if (x->op != Op::Shr || x->ty != Ty::I64 || !x->ops[1]->is_const() || x->ops[1]->imm < 58 ||
            x->ops[1]->imm >= 64)
            continue;
        auto ib = IRBuilder(f).before(i);
        Inst* bits = ib.constant(Ty::I64, i64(u64(q->ops[0]->imm) << offset));
        i->ops[0] = ib.make(Op::Shr, Ty::I64, {bits, x});
        touch(i);
        changed = true;
    }
    if (changed) eliminate_dead_code(f);
}

// Keep adjacent values with an identical destination together when
// splitting a bounded field into a tree of comparisons. Leave profiled
// switches alone since their weights depend on the original ranges.
inline void merge_field_cases(Function& f) {
    if (f.profiled || f.switches.empty()) return;
    for (Block* b : f.blocks) {
        Inst* t = b->terminator();
        if (!t || t->op != Op::Switch) continue;
        Inst* key = t->ops[0];
        if (key->op == Op::Trunc) key = key->ops[0];
        if (key->op != Op::Shr || key->ty != Ty::I64 || !key->ops[1]->is_const() ||
            key->ops[1]->imm < 58 || key->ops[1]->imm >= 64) continue;
        SwitchTable& sw = f.switches[t->imm];
        if (sw.weights != ~0u || sw.end - sw.begin < 4) continue;
        u32 out = sw.begin;
        for (u32 j = sw.begin; j < sw.end; ++j) {
            SwitchCase c = f.switch_cases[j];
            if (out > sw.begin) {
                SwitchCase& prev = f.switch_cases[out - 1];
                if (prev.succ == c.succ && prev.hi < c.lo && prev.hi + 1 == c.lo) {
                    prev.hi = c.hi;
                    continue;
                }
            }
            f.switch_cases[out++] = c;
        }
        sw.end = out;
    }
}

// A hoisted address beyond the largest scaled LDR immediate already
// needs a register. Use it as the base for nearby scalar memory operands
// instead of keeping a register live across the loop for every field.
inline void share_field_bases(Function& f) {
    UseLists uses;
    uses.build(f);
    Vec<Pair<Inst*, Inst*>> edits;
    for (Block* b : f.blocks) {
        Inst* base = nullptr;
        for (Inst* i : b->insts) {
            if (i->op != Op::Add || i->ty != Ty::I64 || !i->ops[1]->is_const() || i->ops[1]->imm < 32768)
                continue;
            // Stay in the unscaled offset range even for unaligned fields.
            auto direct = [&](const Inst* u) {
                return (u->op == Op::Load || (u->op == Op::Store && u->ops[1] != i)) && u->ops[0] == i;
            };
            if (base && i->ops[0] == base->ops[0] && u64(i->ops[1]->imm - base->ops[1]->imm) < 256
                && std::ranges::all_of(uses.of(i), direct))
                edits.push_back({i, base});
            else
                base = i;
        }
    }
    for (auto [addr, base] : edits) {
        i64 delta = addr->ops[1]->imm - base->ops[1]->imm;
        set_operand(addr, 0, base);
        set_operand(addr, 1, IRBuilder(f).entry_const(Ty::I64, delta));
    }
}

inline void lower(const Module& m, Function& f) {
    bounded_tests(f);
    merge_field_cases(f);
    for (Block* b : f.blocks) {
        Plan p{b};
        if (p.match(f)) {
            p.emit(m, f);
            // Reuse lane words and top-bit fields across the dispatch joins.
            local_value_numbering(m, f);
            share_field_bases(f);
            eliminate_dead_code(f);
            compute_rpo(f);
            compute_dominators(f);
            return;
        }
    }
}
} // namespace Ftl::Backend::LaneMask
