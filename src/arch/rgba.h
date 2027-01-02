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
inline void blend_neon(IRBuilder& loop, Inst* src, Inst* plane, Inst* dst, Inst* delta,
                       Inst* opaque, Inst* shuffle, Inst* ones, int groups, Inst** next = nullptr) {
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
    // Return the advanced input cursors immediately after their four
    // loads so each group can be folded into one post-indexed LD1.
    const bool stream = next != nullptr;
    Inst* a = delta ? plus(loop, src, delta) : src;
    Inst* b = delta ? plus(loop, plane, delta) : plane;
    Inst* out = delta ? plus(loop, dst, delta) : dst;
    Inst *x[4], *y[4], *t[4][2], *round[4][2];
    if constexpr (target_os_macos) {
        for (int j = 0; j < groups; ++j) x[j] = load(a, j);
        if (stream) next[0] = loop.offset(a, 64);
        for (int j = 0; j < groups; ++j) y[j] = load(b, j);
        if (stream) next[1] = loop.offset(b, 64);
    } else {
        for (int j = 0; j < groups; ++j) {
            x[j] = load(a, j);
            y[j] = load(b, j);
        }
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
    Inst* packed[4];
    for (int j = 0; j < groups; ++j) {
        Inst* lo = vec(neon_raddhn(false), {t[j][0], round[j][0]});
        Inst* all = vec(neon_raddhn(true), {lo, t[j][1], round[j][1]});
        packed[j] = stream ? all : logic(Op::Or, all, opaque);
        if constexpr (!target_os_macos) loop.store(Ty::V128, loop.offset(out, 16 * j), packed[j])->set_align(1);
    }
    // Release the rounding temporaries before requesting consecutive
    // result registers for a single four-vector ST1.
    if (stream)
        for (int j = 0; j < groups; ++j) packed[j] = logic(Op::Or, packed[j], opaque);
    if constexpr (target_os_macos)
        for (int j = 0; j < groups; ++j) loop.store(Ty::V128, loop.offset(out, 16 * j), packed[j])->set_align(1);
}

// Zero the two alpha weights in each pixel. After the rounding XOR,
// the high product of 32768 and 512 packs to opaque alpha. The last
// four qwords are two lane-local shuffles of the foreground alone.
constexpr u64 blend_masks[] = {
    0x00007f807f807f80ULL, 0x8080808080808080ULL, 0x8000800080008000ULL, 0x0200010101010101ULL,
    0x8080030303030303ULL, 0x8080070707070707ULL, 0x80800b0b0b0b0b0bULL, 0x80800f0f0f0f0f0fULL,
};

inline void blend_avx2(const Module& m, IRBuilder& init, IRBuilder& loop, Inst* src, Inst* plane, Inst* dst,
                       Inst* delta, Ty width) {
    const bool ymm = width == Ty::V256;
    Inst* shuffle = init.make(Op::VConst, width);
    // AVX2 shuffles the interleaved pairs, with alpha at bytes 6 and 14.
    u8 indices[32];
    for (int k = 0; k < 32; ++k) indices[k] = (k & 6) == 6 ? 0x80 : 6 + (k & 8);
    shuffle->imm = pool_constant(m, init.f, indices, ymm ? 32 : 16);
    shuffle->mem = Ty::I8;
    // Load the full mask in one instruction, including the XMM tail.
    auto mask = [&](int n) {
        u64 lanes[4] = {blend_masks[n], blend_masks[n], blend_masks[n], blend_masks[n]};
        Inst* v = init.make(Op::VConst, width);
        v->imm = pool_constant(m, init.f, reinterpret_cast<const u8*>(lanes), ymm ? 32 : 16);
        v->mem = Ty::I64;
        return v;
    };
    auto bin = [&](i64 enc, Inst* a, Inst* b) {
        Inst* v = loop.make(Op::VOp, width, {a, b});
        v->imm = enc | (ymm ? vop_l256 | vop_d256 | vop_x256 | vop_y256 : 0);
        return v;
    };
    auto load = [&](Inst* ptr) {
        Inst* v = loop.load(width, width, plus(loop, ptr, delta));
        v->set_align(1);
        return v;
    };
    Inst *flip = mask(0), *center = mask(1), *round = mask(2), *scale = mask(3);
    // Center at the loads so the XOR can use a memory operand. The
    // shuffled alpha is now a^128. XOR 0x80 restores a, and 0x7f
    // yields 255-a. The two padding weights remain zero.
    Inst *fg = bin(0xef, center, load(src)), *bg = bin(0xef, center, load(plane));
    auto half = [&](int unpack) {
        Inst* pair = bin(unpack, fg, bg);
        Inst* alpha = bin(1 << vop_map_shift, pair, shuffle); // VPSHUFB
        Inst* weights = bin(0xef, alpha, flip); // a, 255-a
        // VPMADDUBSW cannot saturate: centered bytes times weights
        // summing to 255 give a sum in [-32640, 32385].
        Inst* sum = bin((1 << vop_map_shift) | 4, weights, pair);
        // Toggle bit 15 to add 128*255 + 128. For this biased sum u,
        // high16(257*u) equals (u + (u >> 8)) >> 8 exactly.
        return bin(0xe4, bin(0xef, sum, round), scale); // VPMULHUW
    };
    Inst* lo = half(0x60); // VPUNPCKLBW
    Inst* hi = half(0x68); // VPUNPCKHBW
    Inst* result = bin(0x67, lo, hi); // VPACKUSWB also sets alpha.
    loop.store(width, plus(loop, dst, delta), result)->set_align(1);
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

    constexpr bool apple = arch_info.arch == Arch::A64 && target_os_macos;
    const bool neon = a64_cortex_a76 || apple;
    const int groups = a64_cortex_a76 ? 4 : 1;
    constexpr bool avx2 = target_is_x64 && target_os_windows;
    const int step = 4 * groups;
    Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
    Inst* enough = ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, step));
    Inst* valid = ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I32, 0x80000000LL));
    Inst *safe, *distance = nullptr;
    if constexpr (avx2 || apple) {
        // Subtract one so that in-place and backward writes compare as
        // large unsigned distances. The nearer forward plane limits the
        // vector width. Each group stores before the next group loads.
        auto address = [&](Inst* ptr) {
            if constexpr (apple)
                return ib.make(Op::And, Ty::I64, {ptr, ib.constant(Ty::I64, 0x00ffffffffffffffLL)});
            return ptr;
        };
        Inst *src = address(p.src), *dst = address(p.dst);
        auto gap = [&](Inst* plane) {
            return ib.offset(ib.make(Op::Sub, Ty::I64, {dst, plane}), -1);
        };
        Inst *fg = gap(src), *bg = gap(plus(ib, src, size));
        distance = ib.make(Op::Select, Ty::I64, {ib.cmp(Op::Ult, fg, bg), fg, bg});
        safe = ib.cmp(Op::Uge, distance, ib.constant(Ty::I64, 4 * step - 1));
    } else {
        safe = separate(ib, p.src, plus(ib, size, size), p.dst, size);
    }
    Inst* vectorize = ib.make(Op::And, Ty::I32, {safe, ib.make(Op::And, Ty::I32, {valid, enough})});
    Inst *wide_end = nullptr, *resume = nullptr;
    if (avx2 && private_zmm_bank(m, f)) {
        // Run eight 16-pixel vectors only on the guarded edge. AVX2
        // handles leftover octets or the whole span on narrower CPUs.
        constexpr int bulk = 128;
        Block *dispatch = f.new_block(), *constants = f.new_block(), *body = f.new_block(), *check = f.new_block();
        ib.end(vectorize, dispatch, c.body);
        dispatch->preds = {c.pre};
        IRBuilder test(f, dispatch), prepare(f, constants), fast(f, body), cleanup(f, check);
        Inst* addr = test.make(Op::GlobalAddr, Ty::I64);
        set_imm(addr, m.avx_vnni_flag);
        Inst* flag = test.load(Ty::I32, Ty::I32, addr);
        Inst* enabled = test.make(Op::And, Ty::I32, {flag, test.constant(Ty::I32, 1)});
        Inst* zero = test.constant(Ty::I32, 0);
        wide_end = test.make(Op::And, Ty::I32, {c.bound, test.constant(Ty::I32, -16)});
        Inst* use = test.make(Op::And, Ty::I32, {enabled, test.cmp(Op::Ne, wide_end, zero)});
        // Shorter forward gaps need a narrower vector path.
        Inst* clear = test.cmp(Op::Uge, distance, test.constant(Ty::I64, 63));
        use = test.make(Op::And, Ty::I32, {use, clear});
        test.branch(test.cmp(Op::Ne, use, zero), constants, setup);
        Inst* words = prepare.make(Op::GlobalAddr, Ty::I64);
        set_imm(words, pool_constant(m, f, reinterpret_cast<const u8*>(blend_masks), sizeof blend_masks));
        prepare.make(Op::VMem, Ty::None, {words})->imm = x86_vmem_blend_setup;
        Inst* bg = plus(prepare, p.src, size);
        // Keep full vectors on the wide path even for short spans.
        // Fall through to one vector at a time for the last 16..127 pixels.
        Block *remainder = f.new_block(), *single = f.new_block();
        IRBuilder more(f, remainder), one(f, single);
        Inst* groups = prepare.make(Op::And, Ty::I32, {c.bound, prepare.constant(Ty::I32, -bulk)});
        Inst* end = bytes(prepare, groups);
        Inst* delta = fast.make(Op::Phi, Ty::I64, {prepare.constant(Ty::I64, 0)});
        prepare.branch(prepare.cmp(Op::Ne, groups, zero), body, remainder);
        auto emit = [&](IRBuilder& b, Inst* offset, int j) {
            auto ptr = [&](Inst* base) { return b.offset(plus(b, base, offset), 4 * j); };
            b.make(Op::VMem, Ty::None, {ptr(p.src), ptr(bg), ptr(p.dst)})->imm = x86_vmem_blend;
        };
        for (int j = 0; j < bulk; j += 16) emit(fast, delta, j);
        Inst* next = fast.offset(delta, 4 * bulk);
        add_operand(delta, next);
        fast.branch(fast.cmp(Op::Ne, next, end), body, remainder);
        Inst* stop = bytes(more, wide_end);
        more.branch(more.cmp(Op::Ne, end, stop), single, check);
        Inst* pos = one.make(Op::Phi, Ty::I64, {end});
        emit(one, pos, 0);
        Inst* advance = one.offset(pos, 64);
        add_operand(pos, advance);
        one.branch(one.cmp(Op::Ne, advance, stop), single, check);
        cleanup.branch(cleanup.cmp(Op::Ult, wide_end, limit), setup, tail);
        resume = init.make(Op::Phi, Ty::I32, {zero, wide_end});
    } else {
        ib.end(vectorize, setup, c.body);
        setup->preds = {c.pre};
    }
    Inst *mask = nullptr, *bias = nullptr, *opaque = nullptr;
    if constexpr (!avx2) {
        mask = splat(init, init.constant(Ty::I32, 0x00ff00ff));
        bias = splat(init, init.constant(Ty::I32, 0x00800080));
        opaque = splat(init, init.constant(Ty::I32, 0xff000000));
    }
    Inst* plane = plus(init, p.src, size);
    Inst *shuffle = nullptr, *ones = nullptr;
    if (neon) {
        constexpr u8 lanes[16] = {3, 3, 3, 3, 7, 7, 7, 7, 11, 11, 11, 11, 15, 15, 15, 15};
        shuffle = init.make(Op::VConst, Ty::V128);
        shuffle->imm = pool_constant(m, init.f, lanes, sizeof(lanes));
        ones = splat(init, init.constant(Ty::I32, -1));
    }
    Inst* start = resume ? resume : init.constant(Ty::I32, 0);
    if constexpr (apple) {
        // Eight 16-pixel groups share one loop branch. Keep a
        // single-group loop for short spans and the last 16..127 pixels.
        Block* small = f.new_block();
        // For a 16..63 byte forward gap, skip both 64-byte loops.
        // Leave the full span for the four-pixel NEON loop below.
        Inst* clear = init.cmp(Op::Uge, distance, init.constant(Ty::I64, 63));
        Inst* bound = init.make(Op::Select, Ty::I32, {clear, c.bound, start});
        constexpr int bulk_groups = 8;
        for (int groups_per_loop : {bulk_groups, 1}) {
            Block *bulk = f.new_block(), *check = f.new_block();
            IRBuilder enter(f, groups_per_loop == bulk_groups ? setup : small), batch(f, bulk), cleanup(f, check);
            Inst* stop = enter.make(Op::And, Ty::I32, {bound, enter.constant(Ty::I32, -16 * groups_per_loop)});
            Inst* end = plus(enter, p.dst, bytes(enter, stop));
            Inst* offset = groups_per_loop == bulk_groups ? nullptr : bytes(enter, start);
            auto cursor = [&](Inst* ptr) {
                return batch.make(Op::Phi, Ty::I64, {offset ? plus(enter, ptr, offset) : ptr});
            };
            bulk->stream_vectors = true;
            Inst *fg = cursor(p.src), *bg = cursor(plane), *dst = cursor(p.dst);
            Inst *next[2] = {fg, bg};
            Inst* advance = dst;
            for (int k = 0; k < groups_per_loop; ++k) {
                blend_neon(batch, next[0], next[1], advance, nullptr, opaque, shuffle, ones, 4, next);
                advance = batch.offset(advance, 64);
            }
            add_operand(fg, next[0]);
            add_operand(bg, next[1]);
            add_operand(dst, advance);
            Block* remainder = groups_per_loop == bulk_groups ? small : wide;
            enter.branch(enter.cmp(Op::Ne, stop, start), bulk, remainder);
            batch.branch(batch.cmp(Op::Ne, advance, end), bulk, check);
            cleanup.branch(cleanup.cmp(Op::Ult, stop, limit), remainder, tail);
            start = stop;
        }
    }
    Block* narrow_setup = nullptr;
    if constexpr (avx2) {
        // A 16..31 byte forward gap cannot run the eight-pixel loop.
        // Leave the entire span for XMM, which also handles four-pixel tails.
        Block *octets = f.new_block(), *check = f.new_block();
        narrow_setup = f.new_block();
        Block* prepare = f.new_block();
        IRBuilder batch(f, octets), cleanup(f, check), masks(f, prepare);
        Inst* clear = init.cmp(Op::Uge, distance, init.constant(Ty::I64, 31));
        Inst* stop = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -8)});
        stop = init.make(Op::Select, Ty::I32, {clear, stop, start});
        Inst* pos = batch.make(Op::Phi, Ty::I32, {start});
        blend_avx2(m, masks, batch, p.src, plane, p.dst, bytes(batch, pos), Ty::V256);
        Inst* advance = batch.make(Op::Add, Ty::I32, {pos, batch.constant(Ty::I32, 8)});
        add_operand(pos, advance);
        init.branch(init.cmp(Op::Ne, stop, start), prepare, narrow_setup);
        masks.branch(nullptr, octets);
        batch.branch(batch.cmp(Op::Ne, advance, stop), octets, check);
        cleanup.branch(cleanup.cmp(Op::Ult, stop, limit), narrow_setup, tail);
        start = stop;
    }
    Inst* i = loop.make(Op::Phi, Ty::I32, {start});
    if constexpr (apple) add_operand(i, start); // Both edges start at the 16-pixel boundary.
    Inst* delta = bytes(loop, i);
    if constexpr (avx2) {
        IRBuilder prepare(f, narrow_setup);
        blend_avx2(m, prepare, loop, p.src, plane, p.dst, delta, Ty::V128);
        prepare.branch(nullptr, wide);
    } else if (neon)
        blend_neon(loop, p.src, plane, p.dst, delta, opaque, shuffle, ones, groups);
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
    if constexpr (!apple && !avx2) init.branch(nullptr, wide);
    Inst* next = loop.make(Op::Add, Ty::I32, {i, loop.constant(Ty::I32, step)});
    add_operand(i, next);
    loop.branch(loop.cmp(Op::Ult, next, limit), wide, tail);
    if constexpr (apple || avx2) next = limit; // Every vector exit has processed exactly this many pixels.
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
