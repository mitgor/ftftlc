// MIT License, see LICENSE
#pragma once
#include "arch/rgba.h"

namespace Ftl::Backend::WordLoops {
inline void lower_bytes(Function& f) {
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (!p.match(f, b, Kind::OrderedBytes)) continue;
        constexpr int step = 4;
        const auto& c = p.c;
        Block *wide = f.new_block(), *tail = f.new_block();
        c.pre->take_last();
        IRBuilder ib(f, c.pre), loop(f, wide), rest(f, tail);
        Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
        ib.end(ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, step)), wide, b);
        wide->preds = {c.pre};
        Inst* index = loop.make(Op::Phi, Ty::I32, {ib.entry_const(Ty::I32, 0)});
        Inst* src = plus(loop, p.src, bytes(loop, index));
        // Read all four bytes of one word before updating any bin.
        // Leave the next word until after the stores so overlapping
        // buffers see exactly the original sequence of updates.
        for (int j = 0; j < step; ++j) {
            Inst* x[4];
            for (int k = 0; k < 4; ++k) x[k] = loop.load(Ty::I64, Ty::I8, loop.offset(src, 4 * j + k));
            for (Inst* v : x) {
                Inst* addr = plus(loop, p.dst, loop.make(Op::Shl, Ty::I64, {v, loop.constant(Ty::I64, 2)}));
                Inst* count = loop.load(Ty::I32, Ty::I32, addr);
                loop.store(Ty::I32, addr, loop.make(Op::Add, Ty::I32, {count, loop.constant(Ty::I32, 1)}));
            }
        }
        Inst* next = loop.make(Op::Add, Ty::I32, {index, loop.constant(Ty::I32, step)});
        add_operand(index, next);
        loop.branch(loop.cmp(Op::Ult, next, limit), wide, tail);
        rest.branch(rest.cmp(Op::Ult, next, c.bound), b, c.exit);
        add_operand(c.iv, next);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "ordered byte histogram");
        }
    }
}
} // namespace Ftl::Backend::WordLoops
