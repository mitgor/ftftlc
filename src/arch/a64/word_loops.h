// MIT License, see LICENSE
#pragma once

#include "ir/builder.h"
#include "arch/rgba.h"
#include "ir/neon_vops.h"
#include "ir/util.h"

namespace Ftl::Backend::WordLoops {
using namespace IR;

constexpr int groups = 4;
inline void vectors(const Plan& p, IRBuilder& setup, IRBuilder& loop, Inst* base, Inst* out,
                    bool symmetric = false) {
    Inst *coeff[16], *acc[groups] = {};
    int packed = p.taps & ~3;
    for (int k = 0; k < packed; k += 4) {
        Inst* block = setup.load(Ty::V128, Ty::V128, setup.offset(p.weights, 4 * k));
        block->set_align(1);
        for (int j = 0; j < 4; ++j) coeff[k + j] = block;
    }
    for (int k = packed; k < p.taps; ++k)
        coeff[k] = splat(setup, setup.load(Ty::I32, Ty::I32, setup.offset(p.weights, 4 * k)));
    Inst* bias = p.bias ? splat(setup, setup.constant(Ty::I32, p.bias)) : nullptr;
    // The usual schedule loads each window once in address order. For
    // mirrored weights, visit taps with the same residue modulo four
    // together so neighboring output vectors can reuse both inputs.
    Inst* window[16 + 4 * (groups - 1)] = {};
    // Give each word residue a base so the remaining displacements
    // are multiples of 16 bytes, encodable by LDP Q even for taps 1..3.
    const bool paired = target_os_macos && symmetric;
    Inst* phase[4] = {base};
    auto load = [&](int t) {
        if (!window[t]) {
            int r = paired ? t % 4 : 0;
            if (!phase[r]) phase[r] = loop.offset(base, 4 * r);
            window[t] = loop.load(Ty::V128, Ty::V128, loop.offset(phase[r], 4 * (t - r)));
            window[t]->set_align(1);
        }
        return window[t];
    };
    int count = symmetric ? p.taps / 2 : p.taps + 4 * (groups - 1);
    for (int t = 0; t < count; ++t) {
        for (int j = 0; j < groups; ++j) {
            int k = symmetric ? t / (count / 4) + 4 * (t % (count / 4)) : t - 4 * j;
            // Mirroring swaps residues 0/3 and 1/2. Finish one pair
            // before starting the other to shorten vector live ranges.
            if (paired) {
                constexpr int order[] = {0, 3, 2, 1};
                k = (k & ~3) + order[k % 4];
            }
            if (k < 0 || k >= p.taps) continue;
            if (paired && j % 2 == 0) {
                load(k + 4 * j);
                load(k + 4 * j + 4);
                load(p.taps - 1 - k + 4 * j);
                load(p.taps - 1 - k + 4 * j + 4);
            }
            Inst* v = load(k + 4 * j);
            if (symmetric) {
                v = loop.make(Op::Add, Ty::V128, {v, load(p.taps - 1 - k + 4 * j)});
                v->mem = Ty::I32;
            }
            if (!k) {
                acc[j] = loop.make(Op::VOp, Ty::V128, {v, coeff[k]});
                acc[j]->imm = packed ? neon_word_product(false, 0) : neon_vop(false, 2, 19); // MUL.4S
            } else {
                acc[j] = loop.make(Op::VOp, Ty::V128, {acc[j], v, coeff[k]});
                acc[j]->imm = k < packed ? neon_word_product(true, k & 3) : neon_vop_mla(2);
            }
        }
    }
    for (int j = 0; j < groups; ++j) {
        Inst* v = acc[j];
        if (bias) {
            v = loop.make(Op::Add, Ty::V128, {v, bias});
            v->mem = Ty::I32;
        }
        if (p.shift) {
            v = loop.make(Op::Shr, Ty::V128, {v, loop.constant(Ty::I32, p.shift)});
            v->mem = Ty::I32;
        }
        loop.store(Ty::V128, loop.offset(out, 16 * j), v)->set_align(1);
    }
}

// Interleave byte positions across independent 32-bit counters. The guard
// makes the input invariant, and the sum modulo 2^32 is independent of order.
template<int banks, int batch>
inline void increments(IRBuilder& loop, Inst* input, Inst* const* bins) {
    Inst* raw[batch / 2];
    for (int j = 0; j < batch / 2; ++j) {
        raw[j] = loop.load(Ty::I64, Ty::I64, loop.offset(input, 8 * j));
        raw[j]->set_align(1);
    }
    // Prepare three addresses for direct counts or a pair for distinct banks.
    // Keep each counter load, add and store together: any bins may alias.
    constexpr int group = banks == 1 ? 3 : banks == 2 ? 2 : 1;
    Inst* addresses[group];
    for (int k = 0; k < 4 * batch; ++k) {
        int i = k;
        if constexpr (banks == 1) {
            // Visit even and odd words in pairs, seven words apart.
            // Advancing each pair by ten modulo sixteen covers every
            // word of its parity once. Start odd byte positions two
            // words earlier to stagger updates across the batch.
            static_assert(batch == 32);
            int pos = k / 16;
            int word = (5 * k + 2 * (k % 2) + 10 * pos - 2 * (pos % 2)) % 16;
            i = 8 * word + pos;
        }
        if constexpr (banks == 2) i = 8 * (k / 2 % (batch / 2)) + 2 * (k / batch) + k % 2;
        Inst* byte = raw[i / 8];
        if (i % 8) byte = loop.make(Op::Shr, Ty::I64, {byte, loop.constant(Ty::I64, 8 * (i % 8))});
        if (i % 8 != 7) byte = loop.make(Op::And, Ty::I64, {byte, loop.constant(Ty::I64, 255)});
        Inst* off = loop.make(Op::Shl, Ty::I64, {byte, loop.constant(Ty::I64, 2)});
        addresses[k % group] = plus(loop, bins[i % banks], off);
        if (k % group != group - 1 && k != 4 * batch - 1) continue;
        for (int j = 0; j <= k % group; ++j) {
            Inst* old = loop.load(Ty::I32, Ty::I32, addresses[j]);
            Inst* inc = loop.make(Op::Add, Ty::I32, {old, loop.constant(Ty::I32, 1)});
            loop.store(Ty::I32, addresses[j], inc);
        }
    }
}

template<int banks, int batch>
inline void histogram(Function& f, const Plan& p, IRBuilder& init, Block* tail, Inst* limit, Inst* slot) {
    Block* wide = f.new_block();
    IRBuilder loop(f, wide);
    if constexpr (banks == 1) {
        // A direct histogram needs no merge index. Keep one advancing
        // pointer and compare it with the end of the last full batch.
        Inst* stop = plus(init, p.src, bytes(init, limit));
        Inst* ptr = loop.make(Op::Phi, Ty::I64, {p.src});
        increments<banks, batch>(loop, ptr, &p.dst);
        Inst* next = loop.offset(ptr, 4 * batch);
        add_operand(ptr, next);
        init.branch(nullptr, wide);
        loop.branch(loop.cmp(Op::Ne, next, stop), wide, tail);
        return;
    }
    Inst* bins[banks];
    bins[0] = p.dst;
    for (int j = 1; j < banks; ++j) bins[j] = init.offset(slot, 1024 * (j - 1));
    Block* done = f.new_block();
    if (a64_cortex_a76) {
        Inst* stop = plus(init, p.src, bytes(init, limit));
        Inst* ptr = loop.make(Op::Phi, Ty::I64, {p.src});
        increments<banks, batch>(loop, ptr, bins);
        Inst* next = loop.offset(ptr, 4 * batch);
        add_operand(ptr, next);
        loop.end(loop.cmp(Op::Ne, next, stop), wide, done);
    } else {
        Inst* i = loop.make(Op::Phi, Ty::I32, {init.constant(Ty::I32, 0)});
        Inst* base = plus(loop, p.src, bytes(loop, i));
        increments<banks, batch>(loop, base, bins);
        Inst* next = loop.make(Op::Add, Ty::I32, {i, loop.constant(Ty::I32, batch)});
        add_operand(i, next);
        loop.end(loop.cmp(Op::Ult, next, limit), wide, done);
    }
    done->preds.push_back(wide);
    Inst* zero = splat(init, init.constant(Ty::I32, 0));
    Inst* start = init.constant(Ty::I64, 0);
    Block* clear = f.new_block();
    init.branch(nullptr, clear);
    for (Block* b : {clear, done}) {
        IRBuilder sub(f, b);
        Inst* off = sub.make(Op::Phi, Ty::I64, {start});
        Inst* ptr[banks];
        for (int j = b == clear ? 1 : 0; j < banks; ++j) ptr[j] = plus(sub, bins[j], off);
        if (b == clear) {
            for (int j = 1; j < banks; ++j)
                for (int k = 0; k < 64; k += 16) sub.store(Ty::V128, sub.offset(ptr[j], k), zero);
        } else {
            // Keep adjacent vectors together for paired Q loads/stores.
            Inst* accum[4];
            for (int j = 0; j < banks; ++j)
                for (int k = 0; k < 4; ++k) {
                    Inst* part = sub.load(Ty::V128, Ty::V128, sub.offset(ptr[j], 16 * k));
                    if (!j)
                        accum[k] = part;
                    else {
                        accum[k] = sub.make(Op::Add, Ty::V128, {accum[k], part});
                        accum[k]->mem = Ty::I32;
                    }
                }
            for (int k = 0; k < 4; ++k) sub.store(Ty::V128, sub.offset(ptr[0], 16 * k), accum[k]);
        }
        Inst* bump = sub.offset(off, 64);
        add_operand(off, bump);
        sub.branch(sub.cmp(Op::Ult, bump, sub.constant(Ty::I64, 1024)), b, b == clear ? wide : tail);
    }
    wide->preds.push_back(wide);
}

// A repeated byte suggests frequent updates to the same counters.
// Only compute this scheduling hint if the sample or validation
// sends us to the general histogram.
inline Inst* prefer_banks(IRBuilder& init, Inst* diff, Inst*& narrow) {
    Inst* dec = init.make(Op::Sub, Ty::I64, {diff, init.constant(Ty::I64, 0x0101010101010101LL)});
    Inst* inv = init.make(Op::Xor, Ty::I64, {diff, init.constant(Ty::I64, -1)});
    Inst* bits = init.make(Op::And, Ty::I64, {inv, dec});
    Inst* high = init.make(Op::And, Ty::I64, {bits, init.constant(Ty::I64, i64(0x8080808080808080ULL))});
    Inst* zero = init.constant(Ty::I64, 0);
    // Small alphabets also tend to share the high bits of each byte.
    Inst* upper = init.make(Op::And, Ty::I64, {diff, init.constant(Ty::I64, i64(0xc0c0c0c0c0c0c0c0ULL))});
    narrow = init.cmp(Op::Eq, upper, zero);
    return init.cmp(Op::Ne, high, zero);
}

inline Inst* sum_lanes(IRBuilder& ib, Inst* x) {
    Inst* sum = ib.make(Op::VOp, Ty::V128, {x});
    sum->imm = neon_sum_words;
    sum->mem = Ty::I32;
    Inst* low = ib.make(Op::VToInt, Ty::I32, {sum});
    low->imm = i64(VToIntKind::Low32);
    return low;
}

// A repeated eight-byte pattern can update its bins once per byte
// position. Verify every complete batch before changing any counter.
// On mismatch the regular banked loop starts from the original input.
inline void repeated_words(Function& f, const Plan& p, Block* entry, Block* dense, Block* tail,
                           Inst* pattern, Inst* limit) {
    Block *scan = f.new_block(), *more = f.new_block(), *done = f.new_block();
    IRBuilder setup(f, entry), check(f, scan), advance(f, more);
    Inst* stop = plus(setup, p.src, bytes(setup, limit));
    Inst* expected = setup.make(Op::Splat, Ty::V128, {pattern});
    expected->mem = Ty::I64;
    setup.branch(nullptr, scan);
    scan->align_loop32 = scan->stream_vectors = true;
    Inst* ptr = check.make(Op::Phi, Ty::I64, {p.src});

    // One whole 32-word batch is in bounds. Reduce the equality masks
    // as a tree. The four lanes sum to -4 only if all 32 words match.
    Inst* masks[8];
    for (int i = 0; i < 8; ++i) {
        Inst* x = check.load(Ty::V128, Ty::V128, check.offset(ptr, 16 * i));
        x->set_align(1);
        masks[i] = check.make(Op::VOp, Ty::V128, {x, expected});
        masks[i]->imm = neon_vop(true, 2, neon_eq);
        masks[i]->mem = Ty::I32;
    }
    for (int n : {4, 2, 1})
        for (int i = 0; i < n; ++i) {
            masks[i] = check.make(Op::And, Ty::V128, {masks[i], masks[i + n]});
            masks[i]->mem = Ty::I32;
        }
    Inst* matched = sum_lanes(check, masks[0]);
    check.branch(check.cmp(Op::Ne, matched, check.constant(Ty::I32, -4)), dense, more);
    Inst* next = advance.offset(ptr, 128);
    add_operand(ptr, next);
    advance.branch(advance.cmp(Op::Ne, next, stop), scan, done);

    // If the verified word is a single repeated byte, eight updates
    // would all hit the same counter. Combine them modulo 2^32.
    Block *single = f.new_block(), *multi = f.new_block();
    IRBuilder choose(f, done), add(f, single), finish(f, multi);
    Inst* low = choose.make(Op::And, Ty::I64, {pattern, choose.constant(Ty::I64, 255)});
    Inst* uniform = choose.make(Op::Mul, Ty::I64, {low, choose.constant(Ty::I64, 0x0101010101010101LL)});
    choose.branch(choose.cmp(Op::Eq, uniform, pattern), single, multi);
    if (!f.profiled) multi->hint_cold = true;
    Inst* idx = add.make(Op::Shl, Ty::I64, {low, add.constant(Ty::I64, 2)});
    Inst* target = plus(add, p.dst, idx);
    Inst* count = add.make(Op::Shl, Ty::I32, {limit, add.constant(Ty::I32, 2)});
    Inst* value = add.load(Ty::I32, Ty::I32, target);
    add.store(Ty::I32, target, add.make(Op::Add, Ty::I32, {value, count}));
    add.branch(nullptr, tail);

    Inst* copies = finish.make(Op::Shr, Ty::I32, {limit, finish.constant(Ty::I32, 1)});
    for (int j = 0; j < 8; ++j) {
        Inst* shifted = finish.make(Op::Shr, Ty::I64, {pattern, finish.constant(Ty::I64, 8 * j)});
        Inst* byte = finish.make(Op::And, Ty::I64, {shifted, finish.constant(Ty::I64, 255)});
        Inst* off = finish.make(Op::Shl, Ty::I64, {byte, finish.constant(Ty::I64, 2)});
        Inst* bin = plus(finish, p.dst, off);
        Inst* old = finish.load(Ty::I32, Ty::I32, bin);
        finish.store(Ty::I32, bin, finish.make(Op::Add, Ty::I32, {old, copies}));
    }
    finish.branch(nullptr, tail);
}

// The OR of all normalized bytes must fit the selected range in
// every lane. Only sixteen true comparisons give a word sum of -4.
inline void check_bins(IRBuilder& reduce, Inst* bits, int last, Block* done, Block* normal) {
    Inst* bound = splat(reduce, reduce.constant(Ty::I32, last * 0x01010101));
    Inst* valid = reduce.make(Op::VOp, Ty::V128, {bound, bits});
    valid->imm = neon_vop(true, 0, neon_ge);
    valid->mem = Ty::I8;
    reduce.branch(reduce.cmp(Op::Eq, sum_lanes(reduce, valid), reduce.constant(Ty::I32, -4)), done, normal);
}

// XOR with the even key maps the two bins to 0 and 1. On these
// values x*x == x, so the two UDOT chains need no separate weight
// vector. Reject any other value before committing either count.
inline void count_two(Function& f, const Plan& p, Block* entry, Block* normal, Block* tail,
                      Inst* base, Inst* key, Inst* limit) {
    Block *body = f.new_block(), *finish = f.new_block(), *done = f.new_block();
    IRBuilder init(f, entry), loop(f, body), reduce(f, finish), store(f, done);
    done->align_loop32 = true;
    Inst* stop = plus(init, p.src, bytes(init, limit));
    Inst* zero = splat(init, init.constant(Ty::I32, 0));
    Inst* mask = init.make(Op::Splat, Ty::V128, {key});
    mask->mem = Ty::I64;
    init.branch(nullptr, body);
    Inst* ptr = loop.make(Op::Phi, Ty::I64, {p.src});
    Inst* all = loop.make(Op::Phi, Ty::V128, {zero});
    Inst* count[2];
    for (Inst*& part : count) part = loop.make(Op::Phi, Ty::V128, {zero});

    // One 32-word batch per iteration. Reduce the validity bits in
    // parallel with the dot products instead of chaining eight ORs.
    Inst* data[8];
    for (int k = 0; k < 8; ++k) {
        data[k] = loop.load(Ty::V128, Ty::V128, loop.offset(ptr, 16 * k));
        data[k]->set_align(1);
    }
    for (Inst*& x : data) {
        x = loop.make(Op::Xor, Ty::V128, {x, mask});
        x->mem = Ty::I8;
    }
    // Two independent dot chains share the validation tree.
    Inst* sums[] = {count[0], count[1]};
    for (int k = 0; k < 8; ++k) {
        Inst*& sum = sums[k & 1];
        sum = loop.make(Op::VOp, Ty::V128, {sum, data[k], data[k]});
        sum->imm = neon_byte_dot(true);
        sum->mem = Ty::I32;
    }
    for (int n : {4, 2, 1})
        for (int k = 0; k < n; ++k) {
            data[k] = loop.make(Op::Or, Ty::V128, {data[k], data[k + n]});
            data[k]->mem = Ty::I8;
        }
    Inst* bits = loop.make(Op::Or, Ty::V128, {all, data[0]});
    bits->mem = Ty::I8;
    Inst* next = loop.offset(ptr, 128);
    add_operand(ptr, next);
    add_operand(all, bits);
    for (int k : {0, 1}) add_operand(count[k], sums[k]);
    loop.branch(loop.cmp(Op::Ne, next, stop), body, finish);

    check_bins(reduce, bits, 1, done, normal);
    Inst* sum = store.make(Op::Add, Ty::V128, {sums[0], sums[1]});
    sum->mem = Ty::I32;
    Inst* odd = sum_lanes(store, sum);
    Inst* total = store.make(Op::Shl, Ty::I32, {limit, store.constant(Ty::I32, 2)});
    Inst* first = plus(store, p.dst, store.make(Op::Shl, Ty::I64, {base, store.constant(Ty::I64, 2)}));
    for (int j : {0, 1}) {
        Inst* bin = store.offset(first, 4 * j);
        Inst* old = store.load(Ty::I32, Ty::I32, bin);
        Inst* delta = j ? odd : store.make(Op::Sub, Ty::I32, {total, odd});
        store.store(Ty::I32, bin, store.make(Op::Add, Ty::I32, {old, delta}));
    }
    store.branch(nullptr, tail);
}

// Subtract the aligned base by XOR. For normalized bytes x in [0,3],
// sum(x * (x & 1)) is the sum of the odd values. This separates ones
// and threes without four parallel equality tests.
inline void count_four(Function& f, const Plan& p, Block* entry, Block* normal, Block* tail,
                       Inst* base, Inst* key, Inst* limit) {
    Block *body = f.new_block(), *finish = f.new_block(), *done = f.new_block();
    IRBuilder init(f, entry), loop(f, body), reduce(f, finish), store(f, done);
    Inst* stop = plus(init, p.src, bytes(init, limit));
    Inst* zero = splat(init, init.constant(Ty::I32, 0));
    Inst* one = splat(init, init.constant(Ty::I32, 0x01010101));
    Inst* aligned = init.make(Op::And, Ty::I64, {key, init.constant(Ty::I64, i64(0xfcfcfcfcfcfcfcfcULL))});
    Inst* mask = init.make(Op::Splat, Ty::V128, {aligned});
    mask->mem = Ty::I64;
    init.branch(nullptr, body);
    body->stream_vectors = true;
    Inst* ptr = loop.make(Op::Phi, Ty::I64, {p.src});
    Inst* all = loop.make(Op::Phi, Ty::V128, {zero});
    Inst* acc[3];
    for (Inst*& sum : acc) sum = loop.make(Op::Phi, Ty::V128, {zero});
    Inst* x = loop.load(Ty::V128, Ty::V128, ptr);
    x->set_align(1);
    x = loop.make(Op::Xor, Ty::V128, {x, mask});
    x->mem = Ty::I8;
    Inst* low = loop.make(Op::And, Ty::V128, {x, one});
    low->mem = Ty::I8;
    auto dot = [&](Inst* acc, Inst* a, Inst* b) {
        Inst* sum = loop.make(Op::VOp, Ty::V128, {acc, a, b});
        sum->imm = neon_byte_dot(true);
        sum->mem = Ty::I32;
        add_operand(acc, sum);
        return sum;
    };
    Inst* values = dot(acc[0], x, one);
    Inst* odds = dot(acc[1], low, one);
    Inst* weighted = dot(acc[2], x, low);
    Inst* bits = loop.make(Op::Or, Ty::V128, {all, x});
    bits->mem = Ty::I8;
    Inst* next = loop.offset(ptr, 16);
    add_operand(ptr, next);
    add_operand(all, bits);
    loop.branch(loop.cmp(Op::Ne, next, stop), body, finish);

    check_bins(reduce, bits, 3, done, normal);
    // Subtractions are modulo 2^32. With fewer than 2^29 words,
    // twice any count still fits, even if a weighted sum wrapped.
    auto sub = [&](Inst* a, Inst* b) { return store.make(Op::Sub, Ty::I32, {a, b}); };
    auto half = [&](Inst* a) { return store.make(Op::Shr, Ty::I32, {a, store.constant(Ty::I32, 1)}); };
    Inst* total = store.make(Op::Shl, Ty::I32, {limit, store.constant(Ty::I32, 2)});
    Inst* odd = sum_lanes(store, odds);
    Inst* odd_sum = sum_lanes(store, weighted);
    Inst* counts[4];
    counts[3] = half(sub(odd_sum, odd));
    counts[1] = sub(odd, counts[3]);
    counts[2] = half(sub(sum_lanes(store, values), odd_sum));
    counts[0] = sub(sub(total, odd), counts[2]);
    base = store.make(Op::And, Ty::I64, {base, store.constant(Ty::I64, 252)});
    Inst* first = plus(store, p.dst, store.make(Op::Shl, Ty::I64, {base, store.constant(Ty::I64, 2)}));
    for (int j = 0; j < 4; ++j) {
        Inst* bin = store.offset(first, 4 * j);
        Inst* old = store.load(Ty::I32, Ty::I32, bin);
        store.store(Ty::I32, bin, store.make(Op::Add, Ty::I32, {old, counts[j]}));
    }
    store.branch(nullptr, tail);
}

// Each key covers two bins that differ in bit 2. A matching byte
// gives -1. Dotting the mask with itself counts both bins, and
// dotting with the bit test counts only the upper bin. Validate the
// total before touching memory, including across both 16-bin passes.
template<int bins>
inline void count_range(Function& f, const Plan& p, Block* entry, Block* normal, Block* tail,
                        Inst* base, Inst* key, Inst* limit) {
    Block *scan = f.new_block(), *check = f.new_block(), *done = f.new_block();
    IRBuilder setup(f, entry), verify(f, check), finish(f, done);
    constexpr i64 mask = 256 - bins;
    base = setup.make(Op::And, Ty::I64, {base, setup.constant(Ty::I64, mask)});
    key = setup.make(Op::And, Ty::I64, {key, setup.constant(Ty::I64, i64(mask * 0x0101010101010101ULL))});
    Inst* stop = plus(setup, p.src, bytes(setup, limit));
    Inst* clear = splat(setup, setup.constant(Ty::I32, i32(0xfbfbfbfbu)));
    Inst* bit = splat(setup, setup.constant(Ty::I32, 0x04040404));
    Inst* zero = splat(setup, setup.constant(Ty::I32, 0));
    Inst* counts[bins / 4];
    Inst* total = nullptr;
    // Four broadcast keys and eight accumulators per pass.
    static_assert(bins == 8 || bins == 16);
    constexpr int width = 8;
    Block* begin = entry;
    for (int first_bin = 0; first_bin < bins; first_bin += width) {
        Block* end = first_bin + width == bins ? check : f.new_block();
        Block* body = first_bin ? f.new_block() : scan;
        IRBuilder init(f, begin), loop(f, body), reduce(f, end);
        Inst *keys[4], *acc[width], *sum[width];
        Inst* ptr = loop.make(Op::Phi, Ty::I64, {p.src});
        for (int k = 0; k < 4; ++k) {
            Inst* delta = init.constant(Ty::I64, (first_bin + k) * 0x0101010101010101LL);
            Inst* x = init.make(Op::Add, Ty::I64, {key, delta});
            keys[k] = init.make(Op::Splat, Ty::V128, {x});
            keys[k]->mem = Ty::I64;
        }
        for (Inst*& a : acc) a = loop.make(Op::Phi, Ty::V128, {zero});
        init.branch(nullptr, body);
        body->stream_vectors = true;
        body->align_loop32 = true;
        Inst* x = loop.load(Ty::V128, Ty::V128, ptr);
        x->set_align(1);
        Inst* low = loop.make(Op::And, Ty::V128, {x, clear});
        low->mem = Ty::I8;
        Inst* high = loop.make(Op::VOp, Ty::V128, {x, bit});
        high->imm = neon_vop(false, 0, neon_eq); // CMTST
        high->mem = Ty::I8;
        for (int k = 0; k < 4; ++k) {
            Inst* match = loop.make(Op::VOp, Ty::V128, {low, keys[k]});
            match->imm = neon_vop(true, 0, neon_eq);
            match->mem = Ty::I8;
            for (int j : {k, k + 4}) {
                sum[j] = loop.make(Op::VOp, Ty::V128, {acc[j], match, j == k ? match : high});
                sum[j]->imm = neon_byte_dot(false);
                sum[j]->mem = Ty::I32;
            }
        }
        Inst* next = loop.offset(ptr, 16);
        add_operand(ptr, next);
        for (int k = 0; k < width; ++k) add_operand(acc[k], sum[k]);
        loop.branch(loop.cmp(Op::Ne, next, stop), body, end);
        // Three ADDPs turn four independent .4S reductions into
        // consecutive bin counts. Only the validation needs a GPR.
        auto pair = [&](Inst* x, Inst* y) {
            Inst* z = reduce.make(Op::VOp, Ty::V128, {x, y});
            z->imm = neon_vop(false, 2, 23);
            z->mem = Ty::I32;
            return z;
        };
        Inst* both = pair(pair(sum[0], sum[1]), pair(sum[2], sum[3]));
        Inst* upper = pair(pair(sum[4], sum[5]), pair(sum[6], sum[7]));
        Inst* lower = reduce.make(Op::Sub, Ty::V128, {both, upper});
        lower->mem = Ty::I32;
        counts[first_bin / 4] = lower;
        counts[first_bin / 4 + 1] = upper;
        total = total ? reduce.make(Op::Add, Ty::V128, {total, both}) : both;
        total->mem = Ty::I32;
        begin = end;
    }
    total = sum_lanes(verify, total);
    Inst* expected = verify.make(Op::Shl, Ty::I32, {limit, verify.constant(Ty::I32, 2)});
    verify.branch(verify.cmp(Op::Eq, total, expected), done, normal);
    Inst* off = finish.make(Op::Shl, Ty::I64, {base, finish.constant(Ty::I64, 2)});
    Inst* first = plus(finish, p.dst, off);
    for (int k = 0; k < bins; k += 4) {
        Inst* bin = finish.offset(first, 4 * k);
        Inst* old = finish.load(Ty::V128, Ty::V128, bin);
        Inst* added = finish.make(Op::Add, Ty::V128, {old, counts[k / 4]});
        Inst* store = finish.store(Ty::V128, bin, added);
        old->set_align(1);
        added->mem = Ty::I32;
        store->set_align(1);
    }
    finish.branch(nullptr, tail);
}

// The highest changed bit in the sample selects an aligned range of
// two to sixteen bins. Validate all bytes before updating the counters.
inline Block* narrow_bins(Function& f, const Plan& p, Block* classify, Block* tail,
                          Inst* pattern, Inst* diff, Inst* limit) {
    Block *normal = f.new_block(), *choose = f.new_block();
    Block *four = f.new_block(), *eight = f.new_block();
    IRBuilder test(f, classify), select(f, choose);
    Inst* base = test.make(Op::And, Ty::I64, {pattern, test.constant(Ty::I64, 254)});
    Inst* key = test.make(Op::Mul, Ty::I64, {base, test.constant(Ty::I64, 0x0101010101010101LL)});
    Inst* changed = test.make(Op::Xor, Ty::I64, {pattern, key});
    Inst* bits = test.make(Op::Or, Ty::I64, {changed, diff});
    Inst* upper = test.make(Op::And, Ty::I64, {bits, test.constant(Ty::I64, i64(0xf0f0f0f0f0f0f0f0ULL))});
    Inst* match = test.cmp(Op::Eq, upper, test.constant(Ty::I64, 0));
    Inst* fits = test.cmp(Op::Ult, p.c.bound, test.constant(Ty::I32, 1 << 29));
    Block *more = f.new_block(), *sixteen = f.new_block(), *two = f.new_block(), *small = f.new_block();
    test.branch(test.make(Op::And, Ty::I32, {match, fits}), more, normal);
    classify->align_loop32 = true;
    two->align_loop32 = true;

    // Check the smallest range first. The two-bin path can reuse
    // the original 32-word limit without rounding a second time.
    IRBuilder tiny(f, more);
    Inst* changes = tiny.make(Op::And, Ty::I64, {bits, tiny.constant(Ty::I64, 0x0e0e0e0e0e0e0e0eLL)});
    tiny.branch(tiny.cmp(Op::Eq, changes, tiny.constant(Ty::I64, 0)), two, small);
    count_two(f, p, two, normal, tail, base, key, limit);

    // Every wider scan includes all complete vectors, leaving at
    // most three words for the scalar loop.
    IRBuilder range(f, small);
    Block* rest = f.new_block();
    Inst* words = range.make(Op::And, Ty::I32, {p.c.bound, range.constant(Ty::I32, -4)});
    Inst* high = range.make(Op::And, Ty::I64, {bits, range.constant(Ty::I64, 0x0c0c0c0c0c0c0c0cLL)});
    range.branch(range.cmp(Op::Eq, high, range.constant(Ty::I64, 0)), four, choose);
    count_range<16>(f, p, sixteen, normal, rest, base, key, words);
    Inst* bit = select.make(Op::And, Ty::I64, {bits, select.constant(Ty::I64, 0x0808080808080808LL)});
    select.branch(select.cmp(Op::Eq, bit, select.constant(Ty::I64, 0)), eight, sixteen);
    count_four(f, p, four, normal, rest, base, key, words);
    count_range<8>(f, p, eight, normal, rest, base, key, words);
    IRBuilder finish(f, rest);
    finish.branch(finish.cmp(Op::Ult, words, p.c.bound), p.c.body, p.c.exit);
    add_operand(p.c.iv, words);
    return normal;
}

inline void widen(Function& f, const Plan& p) {
    const auto& c = p.c;
    int step = p.taps ? 4 * groups : a64_cortex_a76 ? 32 : 8;
    Block *setup = f.new_block(), *tail = f.new_block();
    c.pre->take_last();
    IRBuilder ib(f, c.pre), init(f, setup), rest(f, tail);
    Inst* limit = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, -step)});
    // The A76 direct histogram needs just one full batch.
    Inst* safe = ib.cmp(Op::Uge, c.bound, ib.constant(Ty::I32, p.taps || a64_cortex_a76 ? step : 512));
    Inst* size = bytes(ib, c.bound);
    if (p.taps) {
        // The last scalar index is (n - 1) + (taps - 1).
        Inst* valid = ib.cmp(Op::Ule, c.bound, ib.constant(Ty::I32, -(p.taps - 1)));
        Inst* inputs = ib.offset(size, 4 * (p.taps - 1));
        Inst* a = separate(ib, p.src, inputs, p.dst, size);
        Inst* b = separate(ib, p.weights, ib.constant(Ty::I64, 4 * p.taps), p.dst, size);
        safe = ib.make(Op::And, Ty::I32, {safe, valid});
        safe = ib.make(Op::And, Ty::I32, {safe, ib.make(Op::And, Ty::I32, {a, b})});
    } else {
        Inst* disjoint = separate(ib, p.src, size, p.dst, ib.constant(Ty::I64, 1024));
        safe = ib.make(Op::And, Ty::I32, {safe, disjoint});
    }
    ib.end(safe, setup, c.body);
    setup->preds = {c.pre};

    // Only inspect input after proving disjoint ranges and enough data.
    Inst* next = limit;
    if (!p.taps) {
        Inst* slot = IRBuilder(f).at_index(f.blocks[0], 0).make(Op::Alloca, Ty::I64);
        slot->imm = 3 * 1024;
        slot->set_align(16);
        if (a64_cortex_a76) {
            Block *dense = f.new_block(), *spread = f.new_block();
            Inst* narrow;
            Block *choose = f.new_block(), *medium = f.new_block();
            Inst* pattern = init.load(Ty::I64, Ty::I64, p.src);
            Inst* b = init.load(Ty::I64, Ty::I64, init.offset(p.src, 8));
            pattern->set_align(1);
            b->set_align(1);
            Inst* diff = init.make(Op::Xor, Ty::I64, {pattern, b});
            Block *large = f.new_block(), *small = f.new_block(), *low = f.new_block();
            Block *repeat = f.new_block(), *classify = f.new_block();
            init.branch(init.cmp(Op::Eq, diff, init.constant(Ty::I64, 0)), repeat, classify);
            repeated_words(f, p, repeat, dense, tail, pattern, limit);
            if (a64_dotprod) classify = narrow_bins(f, p, classify, tail, pattern, diff, limit);
            IRBuilder size_test(f, classify);
            Inst* repeats = prefer_banks(size_test, diff, narrow);
            size_test.branch(size_test.cmp(Op::Uge, c.bound, size_test.constant(Ty::I32, 512)), large, small);
            IRBuilder full(f, large), brief(f, small), decide(f, low);
            full.branch(repeats, dense, choose);

            // Short, varied inputs benefit from the direct loop. With a
            // narrow sample the scalar path usually costs less than a
            // merge, unless the words differ only in the low bit of
            // each byte and there is enough work to amortize it.
            brief.branch(narrow, low, spread);
            Inst* upper = decide.make(Op::And, Ty::I64, {diff, decide.constant(Ty::I64, i64(0xfefefefefefefefeULL))});
            Inst* few = decide.cmp(Op::Eq, upper, decide.constant(Ty::I64, 0));
            Inst* enough = decide.cmp(Op::Uge, c.bound, decide.constant(Ty::I32, 128));
            Inst* banked = decide.make(Op::And, Ty::I32, {few, enough});
            Inst* first = decide.constant(Ty::I32, 0);
            decide.branch(banked, dense, c.body);
            add_operand(c.iv, first);

            IRBuilder select(f, choose), two(f, medium);
            select.branch(narrow, medium, spread);
            IRBuilder four(f, dense), direct(f, spread);
            // The direct loop skips scratch setup and reduction. All
            // three loops share the scalar tail and a common limit.
            histogram<1, 32>(f, p, direct, tail, limit, slot);
            histogram<2, 16>(f, p, two, tail, limit, slot);
            histogram<4, 8>(f, p, four, tail, limit, slot);
        } else
            histogram<4, 8>(f, p, init, tail, limit, slot);
    } else {
        Block* wide = f.new_block();
        IRBuilder loop(f, wide);
        Inst* i = loop.make(Op::Phi, Ty::I32, {init.constant(Ty::I32, 0)});
        Inst* delta = bytes(loop, i);
        Inst* base = plus(loop, p.src, delta);
        vectors(p, init, loop, base, plus(loop, p.dst, delta));
        // Only inspect coefficients after both range guards. For even
        // groups of four weights, equal mirrored pairs halve the number
        // of vector products. The sum and product both wrap modulo 2^32.
        const bool mirror = (a64_cortex_a76 || target_os_macos) && p.taps % 8 == 0;
        if (mirror) {
            Block* folded = f.new_block();
            Inst* symmetric = nullptr;
            for (int k = 0; k < p.taps / 2; ++k) {
                auto coeff = [&](int j) {
                    Inst* v = init.load(Ty::I32, Ty::I32, init.offset(p.weights, 4 * j));
                    v->set_align(1);
                    return v;
                };
                Inst* eq = init.cmp(Op::Eq, coeff(k), coeff(p.taps - k - 1));
                symmetric = symmetric ? init.make(Op::And, Ty::I32, {symmetric, eq}) : eq;
            }
            IRBuilder fast(f, folded);
            Inst* j = fast.make(Op::Phi, Ty::I32, {init.constant(Ty::I32, 0)});
            Inst* off = bytes(fast, j);
            vectors(p, init, fast, plus(fast, p.src, off), plus(fast, p.dst, off), true);
            init.branch(symmetric, folded, wide);
            Inst* advance = fast.make(Op::Add, Ty::I32, {j, fast.constant(Ty::I32, step)});
            add_operand(j, advance);
            fast.branch(fast.cmp(Op::Ult, advance, limit), folded, tail);
        } else
            init.branch(nullptr, wide);
        Inst* advance = loop.make(Op::Add, Ty::I32, {i, loop.constant(Ty::I32, step)});
        add_operand(i, advance);
        loop.end(loop.cmp(Op::Ult, advance, limit), wide, tail);
        tail->preds.push_back(wide);
        wide->preds.push_back(wide);
        // Both vector loops stop at limit. Neither advance dominates
        // the shared tail when the symmetry test is present.
        if (!a64_cortex_a76 && !mirror) next = advance;
    }
    rest.branch(rest.cmp(Op::Ult, next, c.bound), c.body, c.exit);
    add_operand(c.iv, next);
    compute_rpo(f);
    compute_dominators(f);
    if (verify_enabled()) {
        verify(f);
        verify_dominance(f, "word loops");
    }
}

inline void lower(Function& f, Kind kind) {
    if (f.blocks.size() < 3) return;
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        Plan p;
        if (p.match(f, b, kind)) {
            widen(f, p);
            if (kind == Kind::Histogram) break; // Bound additional stack space per function.
        }
    }
}
} // namespace Ftl::Backend::WordLoops
