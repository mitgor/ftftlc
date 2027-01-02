// MIT License, see LICENSE
#pragma once
#include "arch/rgba.h"
#include "ir/x86_vops.h"

namespace Ftl::Backend::WordLoops {
using namespace IR;

// Eight 32-bit outputs per register. Broadcast each tap once across
// multiple independent accumulators. Keep wraparound arithmetic throughout.
inline void widen_window(const Module& m, Function& f, const Plan& p) {
    constexpr int groups = 4, step = groups * 8;
    const auto& c = p.c;
    Block *setup = f.new_block(), *wide = f.new_block(), *tail = f.new_block();
    c.pre->take_last();
    IRBuilder ib(f, c.pre), init(f, setup), loop(f, wide), rest(f, tail);
    Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
    Inst* size = bytes(ib, c.bound);
    Inst* safe = ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, step));
    auto require = [&](Inst* x) { safe = ib.make(Op::And, Ty::I32, {safe, x}); };
    require(ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I32, -(p.taps - 1))));
    require(separate(ib, p.src, ib.offset(size, 4 * (p.taps - 1)), p.dst, size));
    require(separate(ib, p.weights, ib.constant(Ty::I64, 4 * p.taps), p.dst, size));
    ib.end(safe, setup, c.body);
    setup->preds = {c.pre};
    Inst* zero = init.constant(Ty::I32, 0);
    Inst* index = loop.make(Op::Phi, Ty::I32, {zero});
    Inst* offset = bytes(loop, index);
    Inst *source = plus(loop, p.src, offset), *output = plus(loop, p.dst, offset);
    auto vec = [](IRBuilder& ir, Op op, std::initializer_list<Inst*> ops) {
        Inst* r = ir.make(op, Ty::V256, ops);
        r->mem = Ty::I32;
        return r;
    };
    Inst* accum[groups] = {};
    for (int k = 0; k < p.taps; ++k) {
        Inst* tap = loop.load(Ty::I32, Ty::I32, loop.offset(p.weights, 4 * k));
        tap->set_align(1);
        Inst* w = vec(loop, Op::Splat, {tap});
        for (int j = 0; j < groups; ++j) {
            Inst* x = loop.load(Ty::V256, Ty::V256, loop.offset(source, 32 * j + 4 * k));
            x->set_align(1);
            Inst* product = loop.make(Op::VOp, Ty::V256, {w, x});
            product->imm = x86_vop_pmull(false, true);
            accum[j] = k ? vec(loop, Op::Add, {accum[j], product}) : product;
        }
    }
    Inst* bias = p.bias ? vec(init, Op::Splat, {init.constant(Ty::I32, p.bias)}) : nullptr;
    for (int j = 0; j < groups; ++j) {
        Inst* v = accum[j];
        if (bias) v = vec(loop, Op::Add, {v, bias});
        if (p.shift) v = vec(loop, Op::Shr, {v, loop.constant(Ty::I32, p.shift)});
        loop.store(Ty::V256, loop.offset(output, j * 32), v)->set_align(1);
    }
    Inst* next = loop.make(Op::Add, Ty::I32, {index, loop.constant(Ty::I32, step)});
    add_operand(index, next);
    Block* paired = nullptr;
    if (private_zmm_bank(m, f)) {
        // Both loops consume 32 outputs and share range, wrap and alias guards.
        paired = f.new_block();
        Inst* addr = init.make(Op::GlobalAddr, Ty::I64);
        set_imm(addr, m.avx_vnni_flag);
        Inst* flag = init.load(Ty::I32, Ty::I32, addr);
        Inst* enabled = init.make(Op::And, Ty::I32, {flag, init.constant(Ty::I32, 1)});
        init.branch(init.cmp(Op::Ne, enabled, zero), paired, wide);
    } else init.branch(nullptr, wide);
    loop.branch(loop.cmp(Op::Ult, next, limit), wide, tail);
    if (paired) {
        IRBuilder pair(f, paired);
        Inst* j = pair.make(Op::Phi, Ty::I32, {zero});
        Inst* off = bytes(pair, j);
        Inst* in = plus(pair, p.src, off);
        Inst* out = plus(pair, p.dst, off);
        Inst* fir = pair.make(Op::VMem, Ty::None, {in, out, p.weights, pair.constant(Ty::I32, p.bias)});
        fir->imm = x86_vmem_fir | p.taps | (p.shift << 8);
        Inst* after = pair.make(Op::Add, Ty::I32, {j, pair.constant(Ty::I32, step)});
        add_operand(j, after);
        pair.branch(pair.cmp(Op::Ult, after, limit), paired, tail);
        next = rest.make(Op::Phi, Ty::I32, {next, after});
    }
    rest.branch(rest.cmp(Op::Ult, next, c.bound), c.body, c.exit);
    add_operand(c.iv, next);
    compute_rpo(f);
    compute_dominators(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "x64 window");
    }
}

inline void lower_windows(const Module& m, Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (p.match(f, b, Kind::Window)) widen_window(m, f, p);
    }
}
} // namespace Ftl::Backend::WordLoops
