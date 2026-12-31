// MIT License, see LICENSE
#pragma once
#include "arch/byte_fields.h"
#include "arch/rgba.h"

namespace Ftl::Backend::Radix {
using namespace IR;

struct Decoder : ByteFields::Stream {
    void lower(Function& f) {
        // Check the remaining length once for ten bytes. Keep position
        // updates on the delimiter exits so digits fall through. A full
        // group carries its partial value, including unsigned overflow.
        constexpr int width = 10;
        Block *loop = f.new_block(), *put = f.new_block(), *step = f.new_block(), *tail = f.new_block(),
              *slow = f.new_block();
        Block* lanes[width] = {loop};
        for (int j = 1; j < width; ++j) lanes[j] = f.new_block();
        pre->take_last();
        IRBuilder init(f, pre);
        auto k = [&](int v) { return init.constant(Ty::I32, v); };
        Inst *zero = k(0), *rad = k(radix), *add = k(bias), *sep = k(delimiter);
        Inst* limit = init.make(Op::Add, Ty::I32, {n, k(1 - width)});
        init.branch(init.cmp(Op::Uge, n, k(width)), loop, slow);
        IRBuilder start(f, loop);
        Inst* i = start.make(Op::Phi, Ty::I32, {zero});
        Inst* c = start.make(Op::Phi, Ty::I32, {zero});
        Inst* v = start.make(Op::Phi, Ty::I32, {zero});
        Inst* ptr = start.make(Op::Add, Ty::I64, {src, start.make(Op::ZExt, Ty::I64, {i})});
        IRBuilder store(f, put);
        Inst* bits = store.make(Op::Phi, Ty::I32);
        Inst* end = store.make(Op::Phi, Ty::I32);
        Inst* acc = v;
        Inst* full = nullptr;
        for (int j = 0; j < width; ++j) {
            Block* hit = f.new_block();
            IRBuilder ib(f, lanes[j]);
            Inst* x = ib.load(Ty::I32, Ty::I8, ib.offset(ptr, j));
            IRBuilder finish(f, hit);
            Inst* consumed = finish.make(Op::Add, Ty::I32, {i, finish.constant(Ty::I32, j + 1)});
            add_operand(bits, acc);
            add_operand(end, consumed);
            finish.branch(nullptr, put);
            // Adjust the byte independently of the accumulator so MADD
            // can consume it directly. The last lane may compute a dead
            // result on a delimiter, but never reads into the next field.
            IRBuilder update(f, j + 1 == width ? lanes[j] : lanes[j + 1]);
            if constexpr (target_os_windows) {
                // Bias the sum, allowing LEA to absorb the displacement.
                Inst* product = update.make(Op::Mul, Ty::I32, {acc, rad});
                Inst* sum = update.make(Op::Add, Ty::I32, {x, product});
                acc = update.make(Op::Add, Ty::I32, {sum, add});
            } else {
                Inst* digit = update.make(Op::Add, Ty::I32, {x, add});
                Inst* product = update.make(Op::Mul, Ty::I32, {acc, rad});
                acc = update.make(Op::Add, Ty::I32, {product, digit});
            }
            if (j + 1 == width) full = ib.make(Op::Add, Ty::I32, {i, ib.constant(Ty::I32, width)});
            ib.branch(ib.cmp(Op::Eq, x, sep), hit, j + 1 == width ? step : lanes[j + 1]);
        }
        Inst* addr = WordLoops::plus(store, dst, WordLoops::bytes(store, c));
        store.store(Ty::I32, addr, bits)->set_align(1);
        Inst* inc = store.make(Op::Add, Ty::I32, {c, store.constant(Ty::I32, 1)});
        store.branch(nullptr, step);
        IRBuilder advance(f, step);
        Inst* next = advance.make(Op::Phi, Ty::I32, {full, end});
        Inst* total = advance.make(Op::Phi, Ty::I32, {c, inc});
        Inst* state = advance.make(Op::Phi, Ty::I32, {acc, zero});
        advance.branch(advance.cmp(Op::Ult, next, limit), loop, tail);
        add_operand(i, next);
        add_operand(c, total);
        add_operand(v, state);
        IRBuilder rest(f, tail);
        rest.branch(rest.cmp(Op::Ult, next, n), slow, exit);
        add_operand(exit->insts.front(), total);
        IRBuilder fallback(f, slow);
        auto resume = [&](Inst* var, Inst* carry) {
            set_operand(var, entry, fallback.make(Op::Phi, Ty::I32, {zero, carry}));
        };
        resume(pos, next);
        resume(count, total);
        resume(value, state);
        fallback.end(nullptr, head);
        head->preds.replace(pre, slow);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "radix");
        }
    }
};
inline void lower(Function& f) {
    for (Block* h : f.blocks) {
        Decoder d{};
        if (d.match(f, h, Decoder::Kind::Radix)) {
            d.lower(f);
            return;
        }
    }
}
} // namespace Ftl::Backend::Radix
