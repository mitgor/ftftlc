// MIT License, see LICENSE
#pragma once

#include "ir/builder.h"
#include "arch/word_loops.h"
#include "ir/neon_vops.h"
#include "ir/x86_vops.h"
#include "ir/util.h"

namespace Ftl::Backend::WordLoops {
using namespace IR;

// Only the guarded operations may touch ZMM16..31. Reject functions
// where allocation or another vector operation could already use them.
inline bool private_zmm_bank(const Module& m, Function& f) {
    if (m.avx_vnni_flag < 0 || !m.dispatch_zmm_dots || m.avx512 || f.avx512_target) return false;
    for (Inst* i : insts_of(f))
        if (i->ty == Ty::V512 || (i->op == Op::VOp && (i->imm & vop_evex))) return false;
    return true;
}

inline Inst* bytes(IRBuilder& ib, Inst* words) {
    return ib.make(Op::Shl, Ty::I64, {ib.make(Op::ZExt, Ty::I64, {words}), ib.constant(Ty::I64, 2)});
}

inline Inst* plus(IRBuilder& ib, Inst* base, Inst* delta) {
    return ib.make(Op::Add, Ty::I64, {base, delta});
}

// Compare canonical byte ranges, including the last input element.
// Mask top-byte tags for the test only. Lengths are bounded by 32-bit counts.
inline Inst* separate(IRBuilder& ib, Inst* a, Inst* n, Inst* b, Inst* m) {
    Inst* mask = ib.constant(Ty::I64, 0x00ffffffffffffffLL);
    a = ib.make(Op::And, Ty::I64, {a, mask});
    b = ib.make(Op::And, Ty::I64, {b, mask});
    Inst* left = ib.cmp(Op::Ule, plus(ib, a, n), b);
    Inst* right = ib.cmp(Op::Ule, plus(ib, b, m), a);
    return ib.make(Op::Or, Ty::I32, {left, right});
}

inline Inst* splat(IRBuilder& ib, Inst* s) {
    Inst* v = ib.make(Op::Splat, Ty::V128, {s});
    v->mem = Ty::I32;
    return v;
}

// Blend four pixels per NEON vector. TBL broadcasts the
// alpha byte within each pixel. Each halfword product sum is <= 65025.
inline void blend_neon(const Module& m, IRBuilder& init, IRBuilder& loop, Inst* src, Inst* plane, Inst* dst,
                       Inst* delta, Inst* opaque, int groups) {
    constexpr u8 lanes[16] = {3, 3, 3, 3, 7, 7, 7, 7, 11, 11, 11, 11, 15, 15, 15, 15};
    Inst* shuffle = init.make(Op::VConst, Ty::V128);
    shuffle->imm = pool_constant(m, init.f, lanes, sizeof(lanes));
    Inst* ones = splat(init, init.constant(Ty::I32, -1));
    auto vec = [&](i64 enc, InitList<Inst*> ops) {
        Inst* v = loop.make(Op::VOp, Ty::V128, ops);
        v->imm = enc;
        return v;
    };
    auto logic = [&](Op op, Inst* a, Inst* b) {
        Inst* v = loop.make(op, Ty::V128, {a, b});
        v->mem = Ty::I8;
        return v;
    };
    auto load = [&](Inst* ptr, int j) {
        Inst* v = loop.load(Ty::V128, Ty::V128, loop.offset(ptr, 16 * j));
        v->set_align(1);
        return v;
    };
    Inst *a = plus(loop, src, delta), *b = plus(loop, plane, delta), *out = plus(loop, dst, delta);
    Inst *x[4], *y[4], *t[4][2], *round[4][2];
    for (int j = 0; j < groups; ++j) {
        x[j] = load(a, j);
        y[j] = load(b, j);
    }
    for (int j = 0; j < groups; ++j) {
        Inst* alpha = vec(1 << vop_map_shift, {x[j], shuffle}); // byte shuffle
        Inst* inv = logic(Op::Xor, alpha, ones);
        for (int k : {0, 1}) t[j][k] = vec(neon_umull(k), {x[j], alpha});
        for (int k : {0, 1}) t[j][k] = vec(neon_umlal(k), {t[j][k], y[j], inv});
    }
    // URSHR computes (t+128)>>8. RADDHN then produces exactly
    // (t+128+((t+128)>>8))>>8 with no intermediate overflow.
    for (int j = 0; j < groups; ++j)
        for (int k : {0, 1}) round[j][k] = vec(neon_urshr8, {t[j][k]});
    for (int j = 0; j < groups; ++j) {
        Inst* lo = vec(neon_raddhn(false), {t[j][0], round[j][0]});
        Inst* all = vec(neon_raddhn(true), {lo, t[j][1], round[j][1]});
        loop.store(Ty::V128, loop.offset(out, 16 * j), logic(Op::Or, all, opaque))->set_align(1);
    }
}

// Four RGBA pixels per vector. RB occupy the low byte of each halfword,
// GA the high byte. Blending A in the spare lane is harmless because
// the result is forced opaque. No saturation or FP rounding required.
inline void blend(const Module& m, Function& f, const Plan& p) {
    const auto& c = p.c;
    Block *setup = f.new_block(), *wide = f.new_block(), *tail = f.new_block();
    c.pre->take_last();
    IRBuilder ib(f, c.pre), init(f, setup), loop(f, wide), rest(f, tail);
    Inst* size = bytes(ib, c.bound);
    // One vector matched four on M4 Max in the widening blend
    // and leaves at most three scalar pixels. Keep four in flight on A76.
    const bool neon = a64_cortex_a76 || (arch_info.arch == Arch::A64 && target_os_macos);
    const int groups = a64_cortex_a76 ? 4 : 1;
    const int step = 4 * groups;
    Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
    Inst* enough = ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, step));
    Inst* valid = ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I32, 0x80000000LL));
    Inst* safe = separate(ib, p.src, plus(ib, size, size), p.dst, size);
    ib.end(ib.make(Op::And, Ty::I32, {safe, ib.make(Op::And, Ty::I32, {valid, enough})}), setup, c.body);
    setup->preds = {c.pre};
    Inst* mask = splat(init, init.constant(Ty::I32, 0x00ff00ff));
    Inst* bias = splat(init, init.constant(Ty::I32, 0x00800080));
    Inst* opaque = splat(init, init.constant(Ty::I32, 0xff000000));
    Inst* plane = plus(init, p.src, size);
    Inst* i = loop.make(Op::Phi, Ty::I32, {init.constant(Ty::I32, 0)});
    Inst* delta = bytes(loop, i);
    if (neon)
        blend_neon(m, init, loop, p.src, plane, p.dst, delta, opaque, groups);
    else {
        auto load = [&](Inst* ptr) {
            Inst* v = loop.load(Ty::V128, Ty::V128, plus(loop, ptr, delta));
            v->set_align(1);
            return v;
        };
        auto op = [&](Op kind, Inst* a, Inst* b, Ty lane = Ty::I16) {
            Inst* v = loop.make(kind, Ty::V128, {a, b});
            v->mem = lane;
            return v;
        };
        auto shift = [&](Inst* v) { return op(Op::Shr, v, loop.constant(Ty::I32, 8)); };
        auto mul = [&](Inst* a, Inst* b) {
            Inst* v = loop.make(Op::VOp, Ty::V128, {a, b});
            v->imm = target_is_x64 ? 0xd5 : neon_vop(false, 1, 19); // PMULLW / MUL.8H
            return v;
        };
        Inst *src = load(p.src), *dst = load(plane);
        Inst* top = op(Op::Shr, src, loop.constant(Ty::I32, 24), Ty::I32);
        Inst* alpha = op(Op::Or, top, op(Op::Shl, top, loop.constant(Ty::I32, 16), Ty::I32));
        Inst* inv = op(Op::Xor, alpha, mask);
        auto pair = [&](Inst* a, Inst* b) {
            Inst* t = mul(a, alpha);
            if constexpr (target_is_x64)
                t = op(Op::Add, t, mul(b, inv));
            else {
                t = loop.make(Op::VOp, Ty::V128, {t, b, inv});
                t->imm = neon_vop_mla(1);
            }
            t = op(Op::Add, t, bias);
            return op(Op::Add, t, shift(t));
        };
        Inst* rb = shift(pair(op(Op::And, src, mask), op(Op::And, dst, mask)));
        Inst* ga = pair(shift(src), shift(dst));
        Inst* g = op(Op::Shl, shift(ga), loop.constant(Ty::I32, 8));
        Inst* result = op(Op::Or, op(Op::Or, rb, g), opaque);
        loop.store(Ty::V128, plus(loop, p.dst, delta), result)->set_align(1);
    }
    init.branch(nullptr, wide);
    Inst* next = loop.make(Op::Add, Ty::I32, {i, loop.constant(Ty::I32, step)});
    add_operand(i, next);
    loop.branch(loop.cmp(Op::Ult, next, limit), wide, tail);
    rest.branch(rest.cmp(Op::Ult, next, c.bound), c.body, c.exit);
    add_operand(c.iv, next);
    compute_rpo(f);
    compute_dominators(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "RGBA");
    }
}

inline void lower_rgba(const Module& m, Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (p.match(f, b, Kind::Rgba)) blend(m, f, p);
    }
}
} // namespace Ftl::Backend::WordLoops
