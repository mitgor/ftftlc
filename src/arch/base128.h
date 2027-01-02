// MIT License, see LICENSE
#pragma once
#include "arch/byte_fields.h"

namespace Ftl::Backend::Base128 {
using namespace IR;

// Version a byte recurrence that resets its shift and value at every
// terminator. Keep the scalar path for short tails and long continuations.
struct Decoder : ByteFields::Stream {
    void lower(Function& f) {
        // Duplicate the store and backedge to avoid a jump per value.
        const bool insert = target_os_macos;
        const bool split_exits = a64_cortex_a76 || insert || (target_is_x64 && target_os_windows);
        Block *loop = f.new_block(), *put = f.new_block(), *tail = f.new_block(), *fallback = f.new_block();
        // Keep the first continuation tests in the same 32-byte
        // fetch region regardless of the preceding function's size.
        if (split_exits) {
            f.align = max<u32>(32, f.align);
            loop->align_loop32 = true;
        }
        Block* lanes[5] = {loop};
        for (int j = 1; j < 5; ++j) lanes[j] = f.new_block();
        pre->take_last();
        IRBuilder init(f, pre);
        Inst* zero = init.constant(Ty::I32, 0);
        // For n >= 5 the test i < n-4 leaves room for the entire chain.
        // Never speculate the next byte over a terminator or its store.
        Inst* limit = init.make(Op::Add, Ty::I32, {n, init.constant(Ty::I32, -4)});
        init.branch(init.cmp(Op::Ugt, n, init.constant(Ty::I32, 4)), loop, fallback);
        IRBuilder start(f, loop);
        Inst* i = start.make(Op::Phi, Ty::I32, {zero});
        Inst* c = start.make(Op::Phi, Ty::I32, {zero});
        Inst* ptr = start.make(Op::Add, Ty::I64, {src, start.make(Op::ZExt, Ty::I64, {i})});
        IRBuilder store(f, put);
        Inst* bits = split_exits ? nullptr : store.make(Op::Phi, Ty::I32);
        Inst* next = store.make(Op::Phi, Ty::I32);
        Inst* inc = split_exits ? store.make(Op::Phi, Ty::I32) : nullptr;
        auto emit_word = [&](IRBuilder& out, Inst* value) {
            Inst* index = out.make(Op::ZExt, Ty::I64, {c});
            Inst* off = out.make(Op::Shl, Ty::I64, {index, out.constant(Ty::I32, 2)});
            out.store(Ty::I32, out.make(Op::Add, Ty::I64, {dst, off}), value)->set_align(1);
            return out.make(Op::Add, Ty::I32, {c, out.constant(Ty::I32, 1)});
        };
        Inst* acc = nullptr;
        for (int j = 0; j < 5; ++j) {
            IRBuilder ib(f, lanes[j]);
            Inst* x = ib.load(Ty::I32, Ty::I8, ib.offset(ptr, j));
            auto append = [&](IRBuilder& out, Inst* data) {
                if (!j) return data;
                Inst* part = out.make(Op::Shl, Ty::I32, {data, out.constant(Ty::I32, 7 * j)});
                return out.make(Op::Or, Ty::I32, {acc, part});
            };
            auto masked = [&](IRBuilder& out) {
                return append(out, out.make(Op::And, Ty::I32, {x, out.constant(Ty::I32, 127)}));
            };
            auto advance = [&](IRBuilder& out) {
                return out.make(Op::Add, Ty::I32, {i, out.constant(Ty::I32, j + 1)});
            };
            Inst* high = ib.make(Op::And, Ty::I32, {x, ib.constant(Ty::I32, 128)});
            Block* cont = j == 4 ? fallback : lanes[j + 1];
            if (insert) {
                // Keep the entire byte. AArch64 BFI replaces the previous
                // continuation bit and everything above it. Test the original
                // byte even at shift 28 where only four bits fit.
                if (j) {
                    acc = ib.make(Op::And, Ty::I32, {acc, ib.constant(Ty::I32, (1 << (7 * j)) - 1)});
                    acc = append(ib, x);
                } else acc = x;
            }
            if (split_exits) {
                // Let continuations fall through. A terminating byte is
                // already below 128, so shift it directly into
                // the result without masking its payload first.
                Block* hit = f.new_block();
                IRBuilder finish(f, hit);
                Inst* done = emit_word(finish, insert ? acc : append(finish, x));
                Inst* pos1 = advance(finish);
                finish.branch(finish.cmp(Op::Ult, pos1, limit), loop, put);
                add_operand(i, pos1);
                add_operand(c, done);
                add_operand(inc, done);
                add_operand(next, pos1);
                ib.branch(ib.cmp(Op::Eq, high, zero), hit, cont);
                if (j < 4 && !insert) {
                    IRBuilder more(f, cont);
                    acc = masked(more);
                }
            } else {
                acc = masked(ib);
                add_operand(bits, acc);
                add_operand(next, advance(ib));
                ib.branch(ib.cmp(Op::Ne, high, zero), cont, put);
            }
        }
        if (split_exits)
            store.branch(nullptr, tail);
        else {
            inc = emit_word(store, bits);
            store.branch(store.cmp(Op::Ult, next, limit), loop, tail);
            add_operand(i, next);
            add_operand(c, inc);
        }
        IRBuilder rest(f, tail);
        rest.branch(rest.cmp(Op::Ult, next, n), fallback, exit);
        add_operand(exit->insts.front(), inc);
        // No state has been committed if all five continuation bits were
        // set. Restart that value with the original recurrence.
        IRBuilder slow(f, fallback);
        Inst* old_i = slow.make(Op::Phi, Ty::I32, {zero, i, next});
        Inst* old_c = slow.make(Op::Phi, Ty::I32, {zero, c, inc});
        slow.end(nullptr, head);
        head->preds.replace(pre, fallback);
        set_operand(pos, entry, old_i);
        set_operand(count, entry, old_c);
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "base128");
        }
    }
};

inline void lower(Function& f) {
    for (Block* h : f.blocks) {
        Decoder d{};
        if (d.match(f, h, Decoder::Kind::Base128)) {
            d.lower(f);
            return;
        }
    }
}
} // namespace Ftl::Backend::Base128
