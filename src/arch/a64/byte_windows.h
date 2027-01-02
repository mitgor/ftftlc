// MIT License, see LICENSE
#pragma once
#include "arch/differences.h"

namespace Ftl::Backend::ByteWindows {
// Combine four independent dot products or SADs into one word-vector store.
// Pairwise adds form [sum0, sum1, sum2, sum3] entirely in SIMD registers.
struct Dots {
    CountedLoop c{};
    Inst *src, *dst, *store, *base = nullptr;
    i64 enc, gap;
    int stride;
    bool sad;
    i64 capacity = 0;

    bool match(const Module& m, Function& f, Block* b) {
        if (!a64_dotprod || !counted_loop(b, c) || c.pre->terminator()->op != Op::Br || c.cmp->op != Op::Ult ||
            c.step != 1 || !c.start->is_const(0) || c.iv->ty != Ty::I32 || b->count_leading(Op::Phi) != 1 ||
            c.exit->count_leading(Op::Phi)) return false;
        store = nullptr;
        int loads = 0;
        for (Inst* i : b->insts) {
            if (i->op == Op::Store) {
                if (store || i->mem != Ty::I32 || index_of(i->ops[0]) != c.iv) return false;
                store = i;
            } else if (i->op == Op::Load) {
                if (store || i->mem != Ty::V128 || ++loads > 32) return false;
            } else if (i != c.iv && i != b->terminator() && !is_pure(i->op)) return false;
        }
        if (!store || loads < 2 || !std::has_single_bit(u32(loads))) return false;
        dst = store->ops[0]->ops[0];
        Inst* v = store->ops[1];
        if (dst->block == b || v->op != Op::VToInt || v->imm != i64(VToIntKind::Low32)) return false;
        Inst* sum = v->ops[0];
        if (sum->op != Op::VOp || sum->imm != neon_sum_words) return false;
        Inst* dot = sum->ops[0];
        if (dot->op != Op::VOp || dot->ops.size() != 3) return false;
        enc = dot->imm;
        if (enc != neon_byte_dot(false) && enc != neon_byte_dot(true)) return false;
        constexpr i64 abd = neon_vop(true, 0, neon_abs_diff);
        sad = dot->ops[1]->op == Op::VOp && dot->ops[1]->imm == abd;
        if (sad ? enc != neon_byte_dot(true) : loads > 8) return false;
        stride = loads * 8;
        for (int off = stride - 16; off >= 0; off -= 16) {
            if (dot->op != Op::VOp || dot->imm != enc || dot->ops.size() != 3) return false;
            Inst *a = dot->ops[1], *d = dot->ops[2];
            if (sad) {
                // UDOT(UABD(x, y), ones) sums unsigned absolute differences.
                if (a->op != Op::VOp || a->imm != abd || d->op != Op::Splat || d->imm != 0 ||
                    !d->ops[0]->is_const(0x0101010101010101LL)) return false;
                d = a->ops[1];
                a = a->ops[0];
            }
            if (a->op != Op::Load || d->op != Op::Load || a->block != b || d->block != b) return false;
            auto [x, xo] = base_offset(a->ops[0]);
            auto [y, yo] = base_offset(d->ops[0]);
            if (x != y || xo != off || yo < 0 || yo > INT32_MAX) return false;
            if (!base) base = x, gap = yo - off;
            if (x != base || yo != gap + off) return false;
            dot = dot->ops[0];
        }
        if (dot->op != Op::Splat || !dot->ops[0]->is_const(0) || dot->imm != 0 || base->op != Op::Add ||
            base->ops[1]->op != Op::ZExt) return false;
        Inst* scale = base->ops[1]->ops[0];
        if (!rhs(scale, Op::Shl, std::countr_zero(u32(stride))) || scale->ops[0] != c.iv) return false;
        src = base->ops[0];
        if (src->block == b || scale->ty != Ty::I32 || c.bound->ty != Ty::I32) return false;
        // Inlined callers often pass distinct arrays. One block-count check
        // then proves both planes and the output stay inside their objects.
        if (src->op == Op::GlobalAddr && dst->op == Op::GlobalAddr && src->imm != dst->imm &&
            usize(src->imm) < m.globals.size() && usize(dst->imm) < m.globals.size()) {
            const Global &in = m.globals[src->imm], &out = m.globals[dst->imm];
            if (!in.tls && !out.tls && gap >= 0 && gap < in.size)
                capacity = min((i64(in.size) - gap) / stride, i64(out.size) / 4);
        }
        for (Inst* i : insts_of(f))
            if (i->block != b)
                for (Inst* o : i->ops)
                    if (o->block == b) return false;
        return true;
    }

    bool bounded_by(i64 maximum, Block** reject = nullptr) const {
        if (c.bound->is_const()) return u32(c.bound->imm) <= maximum;
        return entry_decides(c.pre, true, [&](const Inst* g, bool taken) {
            if (g->op != (taken ? Op::Ule : Op::Ugt) || g->ops[0] != c.bound || !g->ops[1]->is_const()) return -1;
            if (u32(g->ops[1]->imm) > maximum) return -1;
            // Keep the successful path contiguous when the other edge
            // is an empty block returning a value to a join.
            if (reject && g->block && g->block->succs.size() == 2 &&
                g->block->terminator()->op == Op::CondBr && g->block->terminator()->ops[0] == g) {
                Block* other = g->block->succs[taken ? 1 : 0];
                if (other->preds.size() == 1 && other->insts.size() == 1 && other->terminator()->op == Op::Br)
                    *reject = other;
            }
            return 1;
        });
    }

    static Inst* read_vector(IRBuilder& loop, Inst* plane, int offset) {
        Inst* x = loop.load(Ty::V128, Ty::V128, loop.offset(plane, offset));
        x->set_align(1);
        return x;
    }

    static Inst* reduce_pair(IRBuilder& loop, Inst* x, Inst* y) {
        return vec(loop, neon_vop(false, 2, 23), {x, y}, Ty::I32); // ADDP.4S
    }

    // Load both planes for two consecutive blocks, then clear
    // each accumulator just before its first dot. Alternate the two
    // chains so both low halves start before the high halves.
    Inst* paired_dots(IRBuilder& loop, Inst* a, Inst* b, int j) const {
        Inst* acc[4];
        for (int k : {0, 2}) {
            Inst *x[2][2], *y[2][2];
            for (int i : {0, 1}) {
                int at = (j + k + i) * stride;
                for (int h : {0, 1}) x[i][h] = read_vector(loop, a, at + 16 * h);
                for (int h : {0, 1}) y[i][h] = read_vector(loop, b, at + 16 * h);
            }
            for (int h : {0, 1})
                for (int i : {0, 1}) {
                    Inst*& sum = acc[k + i];
                    if (!h) sum = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
                    sum = vec(loop, enc, {sum, x[i][h], y[i][h]}, Ty::I32);
                }
        }
        return reduce_pair(loop, reduce_pair(loop, acc[0], acc[1]), reduce_pair(loop, acc[2], acc[3]));
    }

    struct SadPrefix {
        Inst *x[4], *y[4];
    };

    // Rotate through two to four independent 256-byte reductions.
    // The short path already has the first cache line of both planes.
    void sad_group(IRBuilder& loop, Inst* a, Inst* b, int j, Inst* ones, Inst** acc, int count,
                   bool clear_first, const SadPrefix* prefix = nullptr) const {
        auto clear = [&] {
            for (int k = 0; k < count; ++k) acc[k] = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
        };
        // Two blocks have room for a full cache line per plane and
        // block. Triples and quartets use 32 bytes to bound register
        // pressure. Start differences after the next block is loaded.
        const int vectors = count == 2 ? 4 : 2;
        const int lag = count == 2 ? 1 : 2;
        if (clear_first) clear();
        for (int t = 0; t < stride; t += 16 * vectors) {
            Inst *x[8], *y[8];
            auto difference = [&](int u) {
                x[u] = vec(loop, neon_vop(true, 0, neon_abs_diff), {x[u], y[u]}, Ty::I8);
            };
            for (int k = 0; k < count; ++k) {
                int at = (j + k) * stride + t;
                if (prefix && at < 64) {
                    for (int u = 0; u < vectors; ++u) {
                        x[u] = prefix->x[at / 16 + u];
                        y[u] = prefix->y[at / 16 + u];
                    }
                } else {
                    for (int u = 0; u < vectors; ++u) x[vectors * k + u] = read_vector(loop, a, at + 16 * u);
                    for (int u = 0; u < vectors; ++u) y[vectors * k + u] = read_vector(loop, b, at + 16 * u);
                }
                if (k >= lag)
                    for (int u = 0; u < vectors; ++u) difference(vectors * (k - lag) + u);
            }
            // Later groups start their loads before clearing the sums.
            if (!t && !clear_first) clear();
            for (int u = vectors * (count - lag); u < vectors * count; ++u) difference(u);
            for (int u = 0; u < vectors; ++u)
                for (int k = 0; k < count; ++k)
                    acc[k] = vec(loop, enc, {acc[k], x[vectors * k + u], ones}, Ty::I32);
        }
    }

    Inst* sad_four(IRBuilder& loop, Inst* a, Inst* b, int j, Inst* ones, bool clear_first = false) const {
        Inst* acc[4];
        sad_group(loop, a, b, j, ones, acc, 4, clear_first);
        return reduce_pair(loop, reduce_pair(loop, acc[0], acc[1]), reduce_pair(loop, acc[2], acc[3]));
    }

    // Two 32-byte blocks per plane fit one four-register LD1.
    static void load_four(IRBuilder& loop, Inst*& cursor, Inst** values) {
        for (int i = 0; i < 4; ++i) values[i] = read_vector(loop, cursor, 16 * i);
        cursor = loop.offset(cursor, 64);
    }

    // Two pairs of blocks produce one vector of four sums. Issue both
    // low halves before their high halves. Reduce the first pair while
    // the second pair's low dots are in flight.
    template <class Load>
    Inst* dot_quartet(IRBuilder& loop, Load load) const {
        Inst *y[4], *acc[4];
        Inst* lo = nullptr;
        for (int pair : {0, 1}) {
            Inst** x = load(pair, y);
            int k = 2 * pair;
            for (int i : {0, 1}) acc[k + i] = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
            for (int h : {0, 1}) {
                for (int i : {0, 1}) {
                    Inst*& sum = acc[k + i];
                    sum = vec(loop, enc, {sum, x[2 * i + h], y[2 * i + h]}, Ty::I32);
                }
                if (pair && !h) lo = reduce_pair(loop, acc[0], acc[1]);
            }
        }
        return reduce_pair(loop, lo, reduce_pair(loop, acc[2], acc[3]));
    }

    // Enter with the first two A blocks already loaded. Alternate two
    // register groups so the next A load precedes the current B load.
    Inst* stream_dots(IRBuilder& loop, Inst*& a, Inst*& b, Inst* x[2][4], bool more) const {
        return dot_quartet(loop, [&](int pair, Inst** y) {
            if (!pair || more) load_four(loop, a, x[1 - pair]);
            load_four(loop, b, y);
            return x[pair];
        });
    }

    // Start three pairs from B. A fourth at entry would spill a vector,
    // so wait until the first pair has been consumed. Keep B at the
    // midpoint for the last two pairs and advance A throughout.
    void stream_eight(IRBuilder& ib, Inst*& a, Inst*& b, Inst*& lo, Inst*& hi) const {
        Inst* x[4][4];
        load_four(ib, b, x[0]);
        load_four(ib, b, x[1]);
        auto read_pair = [&](int pair) {
            for (int i = 0; i < 4; ++i)
                x[pair][i] = read_vector(ib, b, 64 * (pair - 2) + 16 * i);
        };
        read_pair(2);
        auto group = [&](int start) {
            return dot_quartet(ib, [&](int pair, Inst** y) {
                if (start + pair == 1) read_pair(3);
                load_four(ib, a, y);
                return x[start + pair];
            });
        };
        lo = group(0);
        hi = group(2);
    }

    struct DotPrefix {
        Inst *x[2], *y[2];
    };

    DotPrefix load_dot(IRBuilder& ib, Inst* a, Inst* b, int j) const {
        DotPrefix first;
        for (int h : {0, 1}) first.x[h] = read_vector(ib, a, j * stride + 16 * h);
        for (int h : {0, 1}) first.y[h] = read_vector(ib, b, j * stride + 16 * h);
        return first;
    }

    // A one-block run needs neither an aligned count nor cleanup cursors.
    void single_dot(IRBuilder& one, Inst* a, Inst* b, Inst* out, int j, const DotPrefix* prefix = nullptr) const {
        DotPrefix first = prefix ? *prefix : load_dot(one, a, b, j);
        Inst* acc = WordLoops::splat(one, one.constant(Ty::I32, 0));
        for (int h : {0, 1}) acc = vec(one, enc, {acc, first.x[h], first.y[h]}, Ty::I32);
        Inst* sum = vec(one, neon_sum_words, {acc}, Ty::I32);
        Inst* low = one.make(Op::VToInt, Ty::F32, {sum});
        low->imm = i64(VToIntKind::LowF32);
        one.store(Ty::F32, one.offset(out, 4 * j), low)->set_align(1);
        one.branch(nullptr, c.exit);
    }

    void store_dots(IRBuilder& loop, Inst* a, Inst* b, Inst* out, int j, int count = 4,
                    const DotPrefix* first = nullptr) const {
        // Start both planes' paired loads before clearing accumulators.
        // Four results need 16 input registers and four accumulators.
        Inst *x[8], *y[8];
        if (first) {
            for (int h : {0, 1}) {
                x[h] = first->x[h];
                y[h] = first->y[h];
            }
        }
        for (int k = first ? 1 : 0; k < count; ++k) {
            int at = (j + k) * stride;
            for (int h = 0; h < 2; ++h) x[2 * k + h] = read_vector(loop, a, at + 16 * h);
            for (int h = 0; h < 2; ++h) y[2 * k + h] = read_vector(loop, b, at + 16 * h);
        }
        store_loaded_dots(loop, x, y, out, j, count);
    }

    // Two results fit one 64-bit store. Keep the optional third
    // reduction in a SIMD register right through its word store.
    static void store_short(IRBuilder& loop, Inst* out, int j, Inst* half, Inst* third) {
        Inst* pair = reduce_pair(loop, half, half);
        Inst* low = loop.make(Op::VToInt, Ty::F64, {pair});
        low->imm = i64(VToIntKind::LowF64);
        loop.store(Ty::F64, loop.offset(out, 4 * j), low)->set_align(1);
        if (third) {
            Inst* sum = vec(loop, neon_sum_words, {third}, Ty::I32);
            Inst* word = loop.make(Op::VToInt, Ty::F32, {sum});
            word->imm = i64(VToIntKind::LowF32);
            loop.store(Ty::F32, loop.offset(out, 4 * (j + 2)), word)->set_align(1);
        }
    }

    void store_loaded_dots(IRBuilder& loop, Inst** x, Inst** y, Inst* out, int j, int count) const {
        Inst *acc[4], *half[2];
        for (int k = 0; k < count; ++k) acc[k] = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
        // Start independent dots before consuming their
        // high halves. Collapse each pair as soon as both finish.
        for (int k = 0; k < count; ++k)
            acc[k] = vec(loop, enc, {acc[k], x[2 * k], y[2 * k]}, Ty::I32);
        for (int k = 0; k < count; ++k) {
            acc[k] = vec(loop, enc, {acc[k], x[2 * k + 1], y[2 * k + 1]}, Ty::I32);
            if (k & 1 && count != 3) half[k / 2] = reduce_pair(loop, acc[k - 1], acc[k]);
        }
        if (count < 4) {
            // Finish all three dots before the first reduction. ADDP
            // duplicates the pair, so store only the low two words.
            if (count == 3) half[0] = reduce_pair(loop, acc[0], acc[1]);
            store_short(loop, out, j, half[0], count == 3 ? acc[2] : nullptr);
        } else {
            loop.store(Ty::V128, loop.offset(out, 4 * j), reduce_pair(loop, half[0], half[1]))->set_align(1);
        }
    }

    // ADDV leaves the result in the low word. Use an S-register store
    // to preserve its bits without a round trip through a GPR.
    void store_low_word(Function& f, Inst* sum) const {
        Inst* low = IRBuilder(f).before(store).make(Op::VToInt, Ty::F32, {sum});
        low->imm = i64(VToIntKind::LowF32);
        set_operand(store, 1, low);
        store->mem = Ty::F32;
    }

    Inst* sad_block(IRBuilder& ib, Inst* base, Inst* other, Inst* ones, const SadPrefix* prefix = nullptr) const {
        Inst* acc = nullptr;
        for (int off = 0; off < stride; off += 64) {
            Inst *x[4], *y[4];
            for (int k = 0; k < 4; ++k) x[k] = !off && prefix ? prefix->x[k] : read_vector(ib, base, off + 16 * k);
            for (int k = 0; k < 4; ++k) y[k] = !off && prefix ? prefix->y[k] : read_vector(ib, other, off + 16 * k);
            // Issue both planes' loads before clearing the first sum.
            if (!off) acc = WordLoops::splat(ib, ib.constant(Ty::I32, 0));
            for (int k = 0; k < 4; ++k)
                x[k] = vec(ib, neon_vop(true, 0, neon_abs_diff), {x[k], y[k]}, Ty::I8);
            for (Inst* diff : x) acc = vec(ib, enc, {acc, diff, ones}, Ty::I32);
        }
        return acc;
    }

    // Finish one to three SAD results at a known block offset.
    // The initial group can reuse loads issued before the length tests.
    void finish_short_sad(Function& f, Block* single, Block* pair, Block* triple, Inst* other,
                          Inst* ones, int j, const SadPrefix* prefix = nullptr) const {
        IRBuilder one(f, single);
        Inst* block = sad_block(one, one.offset(src, j * stride), one.offset(other, j * stride), ones, prefix);
        Inst* sum = vec(one, neon_sum_words, {block}, Ty::I32);
        Inst* word = one.make(Op::VToInt, Ty::F32, {sum});
        word->imm = i64(VToIntKind::LowF32);
        one.store(Ty::F32, one.offset(dst, 4 * j), word)->set_align(1);
        one.branch(nullptr, c.exit);

        if (!f.profiled) single->hint_cold = pair->hint_cold = triple->hint_cold = true;
        pair->align_loop32 = true;
        for (int n : {2, 3}) {
            Block* path = n == 2 ? pair : triple;
            IRBuilder body(f, path);
            path->stream_vectors = true;
            Inst* sums[3];
            sad_group(body, src, other, j, ones, sums, n, j != 0, prefix);
            store_short(body, dst, j, reduce_pair(body, sums[0], sums[1]), n == 3 ? sums[2] : nullptr);
            body.branch(nullptr, c.exit);
        }
    }

    // The entry guard guarantees one block. Start its loads before
    // choosing how many independent sums to keep in flight.
    void short_sad(Function& f, Block* first) const {
        IRBuilder init(f, first);
        Inst* ones = init.make(Op::Splat, Ty::V128, {init.constant(Ty::I64, 0x0101010101010101LL)});
        ones->mem = Ty::I64;
        Inst* other = init.offset(src, gap);
        Block *one = f.new_block(), *smaller = f.new_block(), *pair = f.new_block(), *triple = f.new_block();
        SadPrefix prefix;
        for (int i = 0; i < 4; ++i) prefix.x[i] = read_vector(init, src, 16 * i);
        for (int i = 0; i < 4; ++i) prefix.y[i] = read_vector(init, other, 16 * i);
        // Enter the three independent reductions after one test.
        init.branch(init.cmp(Op::Eq, c.bound, init.constant(Ty::I32, 3)), triple, smaller);
        IRBuilder choose(f, smaller);
        choose.branch(choose.cmp(Op::Eq, c.bound, choose.constant(Ty::I32, 2)), pair, one);
        triple->align_loop32 = true;
        finish_short_sad(f, one, pair, triple, other, ones, 0, &prefix);
    }

    void sad_tail(Function& f, Block* check, Inst* aligned, bool direct = false) {
        // This A76 path has a separate output array and a 256-byte
        // stride. Keep the matched loop index for its last 1-3 blocks.
        // Load 64 bytes from each plane before issuing the differences.
        Inst* sum = store->ops[1]->ops[0];
        Inst* ones = sum->ops[0]->ops[2];
        auto ib = IRBuilder(f).before(sum);
        Inst* other = ib.offset(base, gap);
        Inst* acc = sad_block(ib, base, other, ones);
        set_operand(sum, 0, acc);
        store_low_word(f, sum);
        if (direct || c.bound->is_const()) {
            c.body->preds.set(c.pre_idx, check);
            set_operand(c.iv, c.pre_idx, aligned);
        } else {
            c.body->preds.push_back(check);
            add_operand(c.iv, aligned);
        }
        IRBuilder(f, check).end(nullptr, c.body);
    }

    // A longer SAD loop processes sixteen blocks per trip, leaving
    // up to three quartets before the original single-block loop.
    void sad_quartets(Function& f, Block* entry, Inst* end, Inst* limit, Inst* ones) {
        Block *four = f.new_block(), *tail = f.new_block();
        IRBuilder init(f, entry), loop(f, four), rest(f, tail);
        Inst* aligned = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -4)});
        Inst* stop = plus(init, dst, bytes(init, aligned));
        Inst* shift = init.constant(Ty::I64, std::countr_zero(u32(stride)));
        Inst* offset = init.make(Op::Shl, Ty::I64, {init.make(Op::ZExt, Ty::I64, {end}), shift});
        Inst* first = plus(init, src, offset);
        Inst* other = init.offset(first, gap);
        Block* check = f.new_block();
        init.end(init.cmp(Op::Ne, aligned, end), four, check);
        check->preds = {entry};
        four->preds = {entry, four};
        Inst* a = loop.make(Op::Phi, Ty::I64, {first});
        Inst* b = loop.make(Op::Phi, Ty::I64, {other});
        Inst* out = loop.make(Op::Phi, Ty::I64, {limit});
        loop.store(Ty::V128, out, sad_four(loop, a, b, 0, ones))->set_align(1);
        Inst* next_a = loop.offset(a, 4 * stride);
        Inst* next_b = loop.offset(b, 4 * stride);
        add_operand(a, next_a);
        add_operand(b, next_b);
        Inst* next = loop.offset(out, 16);
        add_operand(out, next);
        loop.end(loop.cmp(Op::Ne, next, stop), four, tail);
        tail->preds = {four};
        rest.branch(rest.cmp(Op::Ult, aligned, c.bound), check, c.exit);

        sad_tail(f, check, aligned);
    }

    // Only the last odd block reaches the old loop. Drop its back edge
    // and store ADDV's low word directly, preserving the integer bits.
    void finish_dot(Function& f, Block* from, Inst* index) {
        c.body->preds.set(c.pre_idx, from);
        set_operand(c.iv, c.pre_idx, index);
        remove_pred(c.body, c.body);
        c.body->take_last();
        IRBuilder(f, c.body).end(nullptr, c.exit);
        store_low_word(f, store->ops[1]->ops[0]);
    }

    // For bounded SAD runs, stop after the last complete group of eight.
    // The final group can only be reached at the proven maximum. No loop
    // counter, pointer updates or final remainder check are needed there.
    void bounded_sad(Function& f, Block* head, Block* wide, Block* tail, int maximum) {
        Block* fallback = f.new_block();
        IRBuilder init(f, head), rest(f, tail);
        Inst* other = init.offset(src, gap);
        Inst* ones = init.make(Op::Splat, Ty::V128, {init.constant(Ty::I64, 0x0101010101010101LL)});
        ones->mem = Ty::I64;
        // The entry guard (or a constant length) guarantees four blocks.
        // Start their loads now. A short run can store the first result
        // vector directly, while a longer one pairs it with the second.
        Block *little = f.new_block(), *cleanup = f.new_block();
        Inst* quartet = init.constant(Ty::I32, 4);
        Inst* first = sad_four(init, src, other, 0, ones);
        init.branch(init.cmp(Op::Ult, c.bound, init.constant(Ty::I32, 8)), little, wide);
        if (!f.profiled) little->hint_cold = true;
        little->align_loop32 = true;
        IRBuilder short_run(f, little);
        short_run.store(Ty::V128, dst, first)->set_align(1);
        // A short run has already stored four results. Use the fixed
        // offsets of the next one to three blocks, avoiding the general
        // tail's rounded count, scaled index and three cursors.
        Block *small = f.new_block(), *pair4 = f.new_block(), *odd4 = f.new_block();
        Block *one4 = f.new_block(), *three4 = f.new_block();
        short_run.branch(short_run.cmp(Op::Eq, c.bound, quartet), c.exit, small);
        IRBuilder pick(f, small), decide(f, odd4);
        pick.branch(pick.cmp(Op::Eq, c.bound, pick.constant(Ty::I32, 6)), pair4, odd4);
        decide.branch(decide.cmp(Op::Eq, c.bound, decide.constant(Ty::I32, 5)), one4, three4);
        finish_short_sad(f, one4, pair4, three4, other, ones, 4);

        tail->align_loop32 = true;
        Block* current = wide;
        for (int j = 0; j < maximum; j += 8) {
            IRBuilder ib(f, current);
            // Keep the loads and independent differences interleaved
            // once the plane offsets exceed the paired-load range.
            current->stream_vectors = true;
            Inst* x = j ? sad_four(ib, src, other, j, ones) : first;
            Inst* y = sad_four(ib, src, other, j + 4, ones, j == 0);
            ib.store(Ty::V128, ib.offset(dst, 4 * j), x)->set_align(1);
            ib.store(Ty::V128, ib.offset(dst, 4 * j + 16), y)->set_align(1);
            if (j + 8 == maximum) {
                ib.branch(nullptr, c.exit);
                break;
            }
            Block* next = f.new_block();
            ib.branch(ib.cmp(Op::Ult, c.bound, ib.constant(Ty::I32, j + 16)), tail, next);
            current = next;
        }
        // Only a partial run needs the rounded count.
        Inst* end = rest.make(Op::And, Ty::I32, {c.bound, rest.constant(Ty::I32, -8)});
        rest.branch(rest.cmp(Op::Ult, end, c.bound), fallback, c.exit);

        // Fewer than eight blocks remain. At most one quartet can
        // fit, so it needs neither an induction variable nor a latch.
        Block *four = f.new_block(), *check = f.new_block();
        IRBuilder test(f, fallback), work(f, four);
        Inst* aligned = test.make(Op::And, Ty::I32, {c.bound, test.constant(Ty::I32, -4)});
        test.branch(test.cmp(Op::Ne, aligned, end), four, check);
        Inst* offset = work.make(Op::Shl, Ty::I64, {work.make(Op::ZExt, Ty::I64, {end}), work.constant(Ty::I64, 8)});
        Inst* a = plus(work, src, offset);
        Inst* b = work.offset(a, gap);
        Inst* limit = plus(work, dst, bytes(work, end));
        work.store(Ty::V128, limit, sad_four(work, a, b, 0, ones, true))->set_align(1);
        work.branch(work.cmp(Op::Ult, aligned, c.bound), check, c.exit);
        IRBuilder(f, check).branch(nullptr, cleanup);

        // One to three blocks remain, and aligned is a multiple of
        // four. Keep a single result on the original indexed path.
        // For two or three results, alternate independent reductions
        // and store the first pair together.
        Block *pair = f.new_block(), *triple = f.new_block(), *multi = f.new_block(), *single = f.new_block();
        IRBuilder which(f, cleanup), select(f, multi);
        Inst* high = which.make(Op::And, Ty::I32, {c.bound, which.constant(Ty::I32, 2)});
        which.branch(which.cmp(Op::Eq, high, which.constant(Ty::I32, 0)), single, multi);
        Inst* n = select.make(Op::ZExt, Ty::I64, {aligned});
        Inst* off = select.make(Op::Shl, Ty::I64, {n, select.constant(Ty::I64, 8)});
        Inst* x = plus(select, src, off);
        Inst* y = select.offset(x, gap);
        Inst* result = plus(select, dst, bytes(select, aligned));
        Inst* odd = select.make(Op::And, Ty::I32, {c.bound, select.constant(Ty::I32, 1)});
        select.branch(select.cmp(Op::Eq, odd, select.constant(Ty::I32, 0)), pair, triple);
        pair->align_loop32 = true;
        pair->stream_vectors = triple->stream_vectors = true;
        for (int count : {2, 3}) {
            IRBuilder ib(f, count == 2 ? pair : triple);
            Inst* acc[3];
            sad_group(ib, x, y, 0, ones, acc, count, false);
            store_short(ib, result, 0, reduce_pair(ib, acc[0], acc[1]), count == 3 ? acc[2] : nullptr);
            ib.branch(nullptr, c.exit);
        }
        sad_tail(f, single, aligned, true);
        remove_pred(c.body, c.body);
        c.body->take_last();
        IRBuilder(f, c.body).end(nullptr, c.exit);
    }

    // Use fixed addresses through the third quartet. Only inputs with
    // 13 to 15 blocks share a partial quartet with the wide loop.
    void dot_tail(Function& f, Block* small, Block* entry, Inst* end, Inst* out, Inst* second) {
        Block *advance = f.new_block(), *group = f.new_block(), *ready = f.new_block();
        Block *little = f.new_block(), *one = f.new_block(), *pair = f.new_block();
        IRBuilder init(f, small), test(f, entry), setup(f, advance), join(f, ready);
        IRBuilder choose(f, little), two(f, pair), single(f, one);
        // The original loop guard excludes zero. Neither short case
        // needs a masked count, merged cursors or an odd-result test.
        init.branch(init.cmp(Op::Ule, c.bound, init.constant(Ty::I32, 2)), little, ready);
        // A single bit distinguishes the two remaining lengths.
        Inst* odd = choose.make(Op::And, Ty::I32, {c.bound, choose.constant(Ty::I32, 1)});
        choose.branch(choose.cmp(Op::Eq, odd, choose.constant(Ty::I32, 0)), pair, one);
        single_dot(single, src, single.offset(src, gap), dst, 0);
        pair->stream_vectors = true;
        store_dots(two, src, two.offset(src, gap), dst, 0, 2);
        two.branch(nullptr, c.exit);

        // A triple and the first quartet use the same fixed bases as
        // the wide loop. Delay merging the pointers until after the store.
        Block *full = f.new_block(), *three = f.new_block(), *merge = f.new_block();
        join.branch(join.cmp(Op::Eq, c.bound, join.constant(Ty::I32, 3)), three, full);
        IRBuilder four(f, full), short_three(f, three);
        full->stream_vectors = three->stream_vectors = true;
        three->align_loop32 = true;
        store_dots(short_three, src, second, dst, 0, 3);
        short_three.branch(nullptr, c.exit);
        store_dots(four, src, second, dst, 0);
        Block *check8 = f.new_block(), *tail = f.new_block();
        IRBuilder eight(f, check8);
        four.branch(four.cmp(Op::Eq, c.bound, four.constant(Ty::I32, 4)), c.exit, check8);
        // The second quartet is still at fixed addresses. An exact
        // eight-block input never needs the shared remainder cursors.
        Block* second_four = f.new_block();
        IRBuilder more(f, second_four);
        second_four->stream_vectors = true;
        store_dots(more, src, second, dst, 4);
        Block* check12 = f.new_block();
        more.branch(more.cmp(Op::Eq, c.bound, more.constant(Ty::I32, 8)), c.exit, check12);

        // Keep 9..11 on a direct path. The shared exit below only
        // handles the final one to three blocks of a 16-block group.
        Block *third = f.new_block(), *short_tail = f.new_block();
        IRBuilder test12(f, check12), twelve(f, third);
        test12.branch(test12.cmp(Op::Ult, c.bound, test12.constant(Ty::I32, 12)), short_tail, third);
        finish_quartet(f, short_tail, src, second, dst, 8, c.bound, 8);
        third->stream_vectors = true;
        store_dots(twelve, src, second, dst, 8);
        twelve.branch(twelve.cmp(Op::Eq, c.bound, twelve.constant(Ty::I32, 12)), c.exit, merge);
        eight.branch(eight.cmp(Op::Uge, c.bound, eight.constant(Ty::I32, 8)), second_four, tail);
        finish_quartet(f, tail, src, second, dst, 4, c.bound, 4);

        // A remainder after a full trip must advance both planes.
        if (!f.profiled) entry->hint_cold = advance->hint_cold = true;
        Inst* left = test.make(Op::And, Ty::I32, {c.bound, test.constant(Ty::I32, 15)});
        test.end(test.cmp(Op::Eq, left, test.constant(Ty::I32, 1)), c.body, advance);
        advance->preds = {entry};
        Inst* n = setup.make(Op::ZExt, Ty::I64, {end});
        Inst* offset = setup.make(Op::Shl, Ty::I64, {n, setup.constant(Ty::I64, 5)});
        Inst* next = plus(setup, src, offset);
        setup.branch(nullptr, group);
        Inst* x = next;
        Inst* y = IRBuilder(f, group).offset(x, gap);
        Inst* rem = left;
        for (int j = 0; j < 16; j += 4) {
            if (j == 12) {
                // Both paths have written three quartets. The short input
                // starts at dst, the long input at the next output.
                group->align_loop32 = true;
                IRBuilder cursors(f, group);
                out = cursors.make(Op::Phi, Ty::I64, {dst, out});
                x = cursors.make(Op::Phi, Ty::I64, {src, next});
                y = cursors.make(Op::Phi, Ty::I64, {second, y});
                rem = c.bound;
            }
            Block* partial = f.new_block();
            IRBuilder check(f, group);
            // At least one block is available at either end. Load it
            // while selecting the number of results to store.
            DotPrefix first;
            const DotPrefix* prefix = nullptr;
            if (!j || j == 12) {
                group->stream_vectors = true;
                first = load_dot(check, x, y, j);
                prefix = &first;
            }
            if (j == 12) check.branch(nullptr, partial);
            else {
                Block* work = f.new_block();
                group = j == 8 ? merge : f.new_block();
                check.branch(check.cmp(Op::Ult, rem, check.constant(Ty::I32, j + 4)), partial, work);
                work->stream_vectors = true;
                IRBuilder ib(f, work);
                store_dots(ib, x, y, out, j, 4, prefix);
                ib.branch(ib.cmp(Op::Eq, rem, ib.constant(Ty::I32, j + 4)), c.exit, group);
            }

            // Keep each pair or triple at its known offset, avoiding
            // three pointer updates and a second branch after the pair.
            Block* select = partial;
            if (j) {
                IRBuilder tail(f, partial);
                select = f.new_block();
                Block* last = f.new_block();
                last->stream_vectors = true;
                IRBuilder single(f, last);
                single_dot(single, x, y, out, j, prefix);
                // At the shared exit the low bits of the original
                // bound encode the one, two or three remaining blocks.
                Inst* count = j == 12 ? tail.make(Op::And, Ty::I32, {rem, tail.constant(Ty::I32, 2)}) : rem;
                tail.branch(tail.cmp(Op::Eq, count, tail.constant(Ty::I32, j == 12 ? 0 : j + 1)), last, select);
            }
            Block *triple = f.new_block(), *doublet = f.new_block();
            IRBuilder pick(f, select), three(f, triple), both(f, doublet);
            if (j == 12) {
                Inst* odd = pick.make(Op::And, Ty::I32, {rem, pick.constant(Ty::I32, 1)});
                pick.branch(pick.cmp(Op::Ne, odd, pick.constant(Ty::I32, 0)), triple, doublet);
            } else pick.branch(pick.cmp(Op::Eq, rem, pick.constant(Ty::I32, j + 3)), triple, doublet);
            // Keep the loads in order and align the triples at both
            // ends of the short path (3 and 15 blocks).
            if (!j || j == 12) {
                triple->stream_vectors = true;
                triple->align_loop32 = true;
            }
            store_dots(three, x, y, out, j, 3, prefix);
            three.branch(nullptr, c.exit);
            doublet->stream_vectors = true;
            store_dots(both, x, y, out, j, 2, prefix);
            both.branch(nullptr, c.exit);
        }
        finish_dot(f, entry, end);
    }

    // One, two or three results remain. The count is relative to
    // the current half, while j addresses the full 32-block trip.
    void finish_quartet(Function& f, Block* partial, Inst* a, Inst* b, Inst* out,
                        int j, Inst* rem, int consumed) {
        Block *one = f.new_block(), *pair = f.new_block(), *triple = f.new_block(), *more = f.new_block();
        IRBuilder check(f, partial), pick(f, more), single(f, one), two(f, pair), three(f, triple);
        if (j == 8) pair->align_loop32 = triple->align_loop32 = true;
        if (j == 4) pair->stream_vectors = triple->stream_vectors = true;
        // A nonempty partial group is guaranteed here. In the first
        // three groups of the second half, overlap the first block's
        // paired loads with selection of the one-, two- or three-dot exit.
        DotPrefix loaded;
        const DotPrefix* prefix = nullptr;
        if (j >= 16 && j < 28) {
            partial->stream_vectors = true;
            loaded = load_dot(check, a, b, j);
            prefix = &loaded;
            one->align_loop32 = true;
        }
        if (j == 16) one->stream_vectors = true;
        // When prefix loads overlap dispatch, align the paired dots.
        // Only 1..3 dots remain and consumed is a multiple of four,
        // so the low two bits suffice for both branches.
        if (prefix) pair->align_loop32 = true;
        auto remaining = [&](IRBuilder& ib, int n) {
            if (!prefix && j != 4) return ib.cmp(Op::Eq, rem, ib.constant(Ty::I32, consumed + n));
            Inst* bit = ib.make(Op::And, Ty::I32, {rem, ib.constant(Ty::I32, 3 - n)});
            return ib.cmp(Op::Eq, bit, ib.constant(Ty::I32, 0));
        };
        check.branch(remaining(check, 1), one, more);
        single_dot(single, a, b, out, j, prefix);
        pick.branch(remaining(pick, 2), pair, triple);
        store_dots(two, a, b, out, j, 2, prefix);
        two.branch(nullptr, c.exit);
        store_dots(three, a, b, out, j, 3, prefix);
        three.branch(nullptr, c.exit);
    }

    // When the first half ends the wide loop, the input and result
    // cursors still name the start of this trip. Use their fixed offsets
    // for the remaining 0..15 blocks instead of reconstructing addresses
    // from the original arrays. Never load across a length check.
    void partial_half(Function& f, Block* entry, Inst* a, Inst* b, Inst* out) {
        IRBuilder test(f, entry);
        Block* next = f.new_block();
        Inst* rem = test.make(Op::And, Ty::I32, {c.bound, test.constant(Ty::I32, 15)});
        test.branch(test.cmp(Op::Eq, rem, test.constant(Ty::I32, 0)), c.exit, next);

        // At each step at least one result remains. After 24 blocks
        // there are at most seven. Split off one and two together
        // so both paths can start loading before the final bit test.
        for (int j = 16; j < 32; j += 4) {
            Block* partial = f.new_block();
            IRBuilder choose(f, next);
            int consumed = j - 16;
            if (j == 24) {
                Block *pair = f.new_block(), *one = f.new_block(), *more = f.new_block();
                IRBuilder pick(f, partial), two(f, pair), single(f, one);
                choose.branch(choose.cmp(Op::Ult, rem, choose.constant(Ty::I32, consumed + 3)), partial, more);
                pair->align_loop32 = true;
                partial->stream_vectors = true;
                DotPrefix first = load_dot(pick, a, b, j);
                Inst* odd = pick.make(Op::And, Ty::I32, {rem, pick.constant(Ty::I32, 1)});
                pick.branch(pick.cmp(Op::Eq, odd, pick.constant(Ty::I32, 0)), pair, one);
                single_dot(single, a, b, out, j, &first);
                store_dots(two, a, b, out, j, 2, &first);
                two.branch(nullptr, c.exit);
                next = more;
                partial = f.new_block();
            }
            if (j == 28) choose.branch(nullptr, partial);
            else {
                IRBuilder test_group(f, next);
                Block* work = f.new_block();
                next = f.new_block();
                // At 24 only a triple can still fall short of four.
                Op op = j == 24 ? Op::Eq : Op::Ult;
                Inst* threshold = test_group.constant(Ty::I32, consumed + (j == 24 ? 3 : 4));
                test_group.branch(test_group.cmp(op, rem, threshold), partial, work);
                work->stream_vectors = true;
                IRBuilder ib(f, work);
                ib.store(Ty::V128, ib.offset(out, 4 * j), paired_dots(ib, a, b, j))->set_align(1);
                ib.branch(ib.cmp(Op::Eq, rem, ib.constant(Ty::I32, consumed + 4)), c.exit, next);
            }

            if (j == 24) {
                IRBuilder three(f, partial);
                partial->align_loop32 = partial->stream_vectors = true;
                store_dots(three, a, b, out, j, 3);
                three.branch(nullptr, c.exit);
            } else finish_quartet(f, partial, a, b, out, j, rem, consumed);
        }
    }

    // x[0] holds the first two blocks of the leading plane. Only
    // look across a group boundary when the next group is guaranteed.
    void stream_half(IRBuilder& ib, Inst*& a, Inst*& b, Inst* out,
                      Inst* x[2][4], bool more = false) const {
        constexpr int count = 16;
        Inst* results[4];
        for (int i = 0; i < count; i += 4)
            results[i / 4] = stream_dots(ib, a, b, x, more || i + 4 < count);
        for (int i = 0; i < count; i += 4)
            ib.store(Ty::V128, ib.offset(out, 4 * i), results[i / 4])->set_align(1);
    }

    // A standalone fifteen starts at the original arrays. After a full
    // half the stream cursors already point to the remaining fifteen.
    // Load the first A pair on each edge so the short entry can
    // keep the original base live without changing the long entry's LD1.
    void stream_fifteen(Function& f, Block* small, Block* check, Block* fallback, Inst* second,
                        Inst* pa, Inst* pb, Inst* next) const {
        Block *join = f.new_block(), *early = f.new_block(), *full = f.new_block();
        IRBuilder start(f, small), test(f, check), ib(f, join);
        start.branch(start.cmp(Op::Eq, c.bound, start.constant(Ty::I32, 15)), early, fallback);
        Inst* mask = test.constant(Ty::I32, 15);
        Inst* rem = test.make(Op::And, Ty::I32, {c.bound, mask});
        test.branch(test.cmp(Op::Eq, rem, mask), full, fallback);
        join->align_loop32 = true;
        join->stream_vectors = early->stream_vectors = full->stream_vectors = true;
        auto enter = [&](Block* entry, Inst*& a, Inst* first[4]) {
            IRBuilder pre(f, entry);
            load_four(pre, a, first);
            pre.branch(nullptr, join);
        };
        Inst *base = src, *initial[4], *advanced[4];
        enter(early, base, initial);
        enter(full, pa, advanced);
        auto merge = [&](Inst* first, Inst* later) {
            return ib.make(Op::Phi, first->ty, {first, later});
        };
        Inst *a = merge(base, pa), *b = merge(second, pb), *out = merge(dst, next);
        Inst *x[2][4], *results[3], *left[6], *right[6];
        for (int i = 0; i < 4; ++i) x[0][i] = merge(initial[i], advanced[i]);
        for (Inst*& result : results) result = stream_dots(ib, a, b, x, true);
        // Only one 32-byte block remains after the last complete pair.
        for (int i = 0; i < 4; ++i) left[i] = x[0][i];
        for (int h : {0, 1}) left[4 + h] = read_vector(ib, a, 16 * h);
        load_four(ib, b, right);
        for (int h : {0, 1}) right[4 + h] = read_vector(ib, b, 16 * h);

        for (int i = 0; i < 3; ++i)
            ib.store(Ty::V128, ib.offset(out, 16 * i), results[i])->set_align(1);
        store_loaded_dots(ib, left, right, out, 12, 3);
        ib.branch(nullptr, c.exit);
    }

    // The wide entries leave at most 15 blocks. Keep four-block
    // groups on fixed offsets and start a short stream for eight.
    void stream_tail(Function& f, Block* entry, Inst* end, Inst* out) {
        IRBuilder init(f, entry);
        Inst* offset = init.make(Op::Shl, Ty::I64, {init.make(Op::ZExt, Ty::I64, {end}), init.constant(Ty::I64, 5)});
        Inst* a = plus(init, src, offset);
        Inst* b = init.offset(a, gap);
        auto any = [&](IRBuilder& ib, int bits) {
            Inst* mask = ib.make(Op::And, Ty::I32, {c.bound, ib.constant(Ty::I32, bits)});
            return ib.cmp(Op::Ne, mask, ib.constant(Ty::I32, 0));
        };
        for (int n : {8, 4, 2}) {
            Block *work = f.new_block(), *next = f.new_block();
            IRBuilder test(f, entry), ib(f, work), merge(f, next);
            test.branch(any(test, n), work, next);
            if (n == 2) {
                store_dots(ib, a, b, out, 0, 2);
                ib.branch(nullptr, next);
            } else {
                work->stream_vectors = true;
                Inst *pa = a, *pb = b, *lo, *hi = nullptr;
                if (n == 8) stream_eight(ib, pa, pb, lo, hi);
                else lo = paired_dots(ib, a, b, 0);
                ib.store(Ty::V128, out, lo)->set_align(1);
                if (hi) ib.store(Ty::V128, ib.offset(out, 16), hi)->set_align(1);

                // An exact group needs no pointer updates or smaller tests.
                Block* advance = f.new_block();
                ib.branch(any(ib, n - 1), advance, c.exit);
                IRBuilder post(f, advance);
                // Eight blocks advanced A by 256 bytes and B by 128.
                if (n == 4) pa = post.offset(pa, 4 * stride);
                pb = post.offset(pb, 4 * stride);
                a = merge.make(Op::Phi, Ty::I64, {a, pa});
                b = merge.make(Op::Phi, Ty::I64, {b, pb});
                out = merge.make(Op::Phi, Ty::I64, {out, post.offset(out, n * 4)});
                post.branch(nullptr, next);
            }
            entry = next;
        }
        IRBuilder test(f, entry);
        Inst* last = test.make(Op::Sub, Ty::I32, {c.bound, test.constant(Ty::I32, 1)});
        test.end(any(test, 1), c.body, c.exit);
        c.exit->preds.push_back(entry);
        finish_dot(f, entry, last);
    }

    // Keep the first two blocks of B live across every 16-result store.
    // Peel the final group so the loop can always read one pair ahead,
    // including on its last trip. The peeled group makes no such read.
    void stream_groups(Function& f, Block* head, Block* wide, Block* last, Inst* safe,
                       Inst* end, Inst* second) {
        Block *small = f.new_block(), *entry = f.new_block();
        Block *fallback = f.new_block(), *check = f.new_block();
        IRBuilder init(f, head), pre(f, entry), loop(f, wide), finish(f, last);
        init.branch(safe, entry, small);
        entry->stream_vectors = wide->stream_vectors = last->stream_vectors = true;
        Inst *base = second, *first[4], *x[2][4];
        load_four(pre, base, first);
        Inst* remaining = pre.make(Op::Sub, Ty::I32, {end, pre.constant(Ty::I32, 16)});
        pre.branch(pre.cmp(Op::Eq, remaining, pre.constant(Ty::I32, 0)), last, wide);

        Inst* carry[4];
        for (int i = 0; i < 4; ++i)
            x[0][i] = carry[i] = loop.make(Op::Phi, Ty::V128, {first[i]});
        Inst* b = loop.make(Op::Phi, Ty::I64, {base});
        Inst* a = loop.make(Op::Phi, Ty::I64, {src});
        Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
        Inst* count = loop.make(Op::Phi, Ty::I32, {remaining});
        Inst *pb = b, *pa = a;
        stream_half(loop, pb, pa, out, x, true);
        Inst* next = loop.offset(out, 64);
        Inst* left = loop.make(Op::Sub, Ty::I32, {count, loop.constant(Ty::I32, 16)});
        for (int i = 0; i < 4; ++i) add_operand(carry[i], x[0][i]);
        add_operand(b, pb);
        add_operand(a, pa);
        add_operand(out, next);
        add_operand(count, left);
        loop.branch(loop.cmp(Op::Ne, left, loop.constant(Ty::I32, 0)), wide, last);

        // A single group arrives directly from the preload.
        auto merge = [&](Inst* initial, Inst* advanced) {
            return finish.make(Op::Phi, initial->ty, {initial, advanced});
        };
        for (int i = 0; i < 4; ++i) x[0][i] = merge(first[i], x[0][i]);
        pb = merge(base, pb);
        pa = merge(src, pa);
        next = merge(dst, next);
        stream_half(finish, pb, pa, next, x);
        next = finish.offset(next, 64);
        finish.branch(finish.cmp(Op::Ult, end, c.bound), check, c.exit);
        stream_fifteen(f, small, check, fallback, second, pa, pb, next);
        // The countdown needs no end pointer. Compute it only for cleanup.
        IRBuilder short_tail(f, fallback);
        Inst* cursor = plus(short_tail, dst, bytes(short_tail, end));
        stream_tail(f, fallback, end, cursor);
    }

    void emit(Function& f) {
        Block *wide = f.new_block(), *tail = f.new_block();
        c.pre->take_last();
        // Use one result vector per trip for runs known to be short.
        const bool small = !sad && stride == 32 && bounded_by(15);
        // Only grow the loop with a proven capacity and no dynamic
        // alias check. A rejected alias check must always stay scalar.
        Block* reject = nullptr;
        const bool large = a64_tuned() && !sad && stride == 32 && capacity >= 64 && !bounded_by(31) &&
                           bounded_by(min(capacity, i64{1} << 27), &reject);
        const bool interleave_sad = a64_cortex_a76 && sad && stride == 256;
        const bool long_sad = interleave_sad && capacity >= 16 && !bounded_by(15) &&
                              bounded_by(min(capacity, i64{1} << 24));
        const int group = large ? 32 : long_sad ? 16 : interleave_sad && capacity >= 8 ? 8 :
                          stride > 32 || small ? 4 : capacity >= 16 ? 16 : 8;
        const bool stream = target_os_macos && large;
        const bool halves = a64_cortex_a76 && large;
        Block *head = c.pre, *direct = nullptr;
        if (long_sad && !c.bound->is_const()) {
            // Enter the original block loop before setting up wide cursors.
            head = f.new_block();
            IRBuilder test(f, c.pre);
            Inst* short_input = test.cmp(Op::Ult, c.bound, test.constant(Ty::I32, 4));
            if (bounded_by(32)) {
                Block* little = f.new_block();
                little->align_loop32 = true;
                test.branch(short_input, little, head);
                short_sad(f, little);
            } else {
                test.end(short_input, c.body, head);
                head->preds = {c.pre};
            }
        }
        if (long_sad && bounded_by(32)) {
            bounded_sad(f, head, wide, tail, bounded_by(16) ? 16 : 32);
            return;
        }
        if (stream && !c.bound->is_const()) {
            head = f.new_block();
            Block* single = f.new_block();
            IRBuilder test(f, c.pre), one(f, single);
            test.branch(test.cmp(Op::Eq, c.bound, test.constant(Ty::I32, 1)), single, head);
            single_dot(one, src, one.offset(src, gap), dst, 0);
            if (reject && !f.profiled) reject->hint_cold = true;

            // The original entry guard excludes zero. For two or three
            // blocks, store the first pair without setting up a stream.
            IRBuilder short_run(f, head);
            direct = f.new_block();
            head = f.new_block();
            short_run.branch(short_run.cmp(Op::Ule, c.bound, short_run.constant(Ty::I32, 3)), direct, head);
            direct->stream_vectors = true;
            IRBuilder pair(f, direct);
            store_dots(pair, src, pair.offset(src, gap), dst, 0, 2);
        }
        IRBuilder init(f, head), loop(f, wide), rest(f, tail);
        const int step = stream || halves ? group / 2 : group;
        Inst* end = init.make(Op::And, Ty::I32, {c.bound, init.constant(Ty::I32, -step)});
        // The aligned count is zero exactly when no full group fits.
        Inst* safe = init.cmp(Op::Ne, end, init.constant(Ty::I32, 0));
        auto require = [&](Inst* test) { safe = init.make(Op::And, Ty::I32, {safe, test}); };
        Inst* second = init.offset(src, gap);
        if (capacity) {
            // Reuse a dominating unsigned length check when present.
            if (!bounded_by(capacity)) require(init.cmp(Op::Ule, c.bound, init.constant(Ty::I32, capacity)));
        } else {
            Inst* n = init.make(Op::ZExt, Ty::I64, {c.bound});
            Inst* size = init.make(Op::Mul, Ty::I64, {n, init.constant(Ty::I64, stride)});
            require(init.cmp(Op::Ule, size, init.constant(Ty::I64, i64{1} << 32)));
            for (Inst* p : {src, second}) require(separate(init, p, size, dst, bytes(init, c.bound)));
        }
        Inst* ones = nullptr;
        if (sad) {
            ones = init.make(Op::Splat, Ty::V128, {init.constant(Ty::I64, 0x0101010101010101LL)});
            ones->mem = Ty::I64;
        }
        if (stream) {
            stream_groups(f, head, wide, tail, safe, end, second);
            if (direct) {
                // Add this predecessor after finish_dot has removed the back edge.
                IRBuilder pair(f, direct);
                Inst* index = pair.constant(Ty::I32, 2);
                pair.branch(pair.cmp(Op::Eq, c.bound, pair.constant(Ty::I32, 3)), c.body, c.exit);
                add_operand(c.iv, index);
            }
            return;
        }
        // The split loop counts down in blocks. Its output cursor is
        // already the cleanup pointer after a complete trip.
        Inst* limit = halves ? nullptr : plus(init, dst, bytes(init, end));
        Block* fallback = large || long_sad ? f.new_block() : c.body;
        Block* last = halves ? f.new_block() : wide;
        Block* short_run = halves ? f.new_block() : fallback;
        init.end(safe, wide, short_run);
        wide->preds = {head, last};
        Inst* a = loop.make(Op::Phi, Ty::I64, {src});
        Inst* b = loop.make(Op::Phi, Ty::I64, {second});
        Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
        // Keep adjacent loads together on both planes for LDP. Alternate
        // halves of long SADs between two independent UDOT chains.
        const bool split = sad && stride >= 64 && !interleave_sad;
        const bool reverse_pairs = target_os_macos && sad && stride == 256;
        // For disjoint static planes with room for a full quartet, stream
        // the first plane with post-indexed LD1. Keep the second on LDP
        // offsets so issue of the two loads can proceed independently.
        const bool stream_first = reverse_pairs && !interleave_sad && capacity >= 4;
        if (reverse_pairs) wide->stream_vectors = true;
        const int batch = reverse_pairs || (a64_cortex_a76 && split) ? 4 : min(stride / 16, 2);
        // Keep A76 results live for paired stores. The disjointness
        // guard makes it safe to defer writes until all loads complete.
        const bool streaming = !sad && stride == 32;
        const bool immediate = streaming && !a64_cortex_a76;
        Inst* results[8];
        Inst *pa = a, *pb = b, *next = out;
        Inst* left = halves ? loop.make(Op::Phi, Ty::I32, {end}) : nullptr;
        Block* partial = halves ? f.new_block() : nullptr;
        if (halves) {
            // Stop after the first sixteen Q8 results when
            // that is the last full half. The second half still uses
            // constant offsets from the same three pointers.
            auto emit_half = [&](IRBuilder& ib, int start) {
                for (int j = start; j < start + step; j += 4) {
                    results[j / 4] = paired_dots(ib, a, b, j);
                    // Issue the first Q8 pair before the last quartet of
                    // dots. Overlap the store with independent input loads.
                    if (j == start + 8)
                        for (int k : {0, 4})
                            ib.store(Ty::V128, ib.offset(out, 4 * (start + k)), results[(start + k) / 4])->set_align(1);
                }
                for (int k : {step - 8, step - 4})
                    ib.store(Ty::V128, ib.offset(out, 4 * (start + k)), results[(start + k) / 4])->set_align(1);
            };
            last->align_loop32 = true;
            emit_half(loop, 0);
            loop.end(loop.cmp(Op::Eq, left, loop.constant(Ty::I32, step)), partial, last);
            last->preds = {wide};
            IRBuilder half(f, last);
            emit_half(half, step);
            pa = half.offset(a, group * stride);
            pb = half.offset(b, group * stride);
            next = half.offset(out, 4 * group);
        }
        for (int j = 0; !halves && j < group; j += 4) {
            if (streaming) {
                if (immediate) store_dots(loop, a, b, out, j);
                else results[j / 4] = paired_dots(loop, a, b, j);
                continue;
            }
            if (interleave_sad) {
                results[j / 4] = sad_four(loop, a, b, j, ones);
                continue;
            }
            Inst *acc[4], *lo = nullptr;
            if (!stream_first)
                for (Inst*& v : acc) v = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
            for (int k = 0; k < 4; ++k) {
                if (stream_first) acc[k] = WordLoops::splat(loop, loop.constant(Ty::I32, 0));
                Inst* other = split ? WordLoops::splat(loop, loop.constant(Ty::I32, 0)) : nullptr;
                for (int t = 0; t < stride; t += 16 * batch) {
                    int at = (j + k) * stride + t;
                    Inst *x[4], *y[4];
                    if (stream_first) load_four(loop, pa, x);
                    else
                        for (int u = 0; u < batch; ++u) x[u] = read_vector(loop, a, at + 16 * u);
                    // For a 16x16 SAD, load A[0:32], A[32:64], B[32:64],
                    // B[0:32]. Reverse only the order of the two B pairs.
                    // The slot still names the same byte range in both planes.
                    for (int u = 0; u < batch; ++u) {
                        int slot = reverse_pairs ? (u ^ 2) : u;
                        y[slot] = read_vector(loop, b, at + 16 * slot);
                    }
                    auto difference = [&](int u) {
                        x[u] = vec(loop, neon_vop(true, 0, neon_abs_diff), {x[u], y[u]}, Ty::I8);
                        y[u] = ones;
                    };
                    // Expose independent UABDs before their dependent dots.
                    if (a64_cortex_a76 && sad)
                        for (int u = 0; u < batch; ++u) difference(u);
                    for (int u = 0; u < batch; ++u) {
                        if (sad && !a64_cortex_a76) difference(u);
                        Inst*& chain = split && (u & 1) ? other : acc[k];
                        chain = vec(loop, enc, {chain, x[u], y[u]}, Ty::I32);
                    }
                }
                if (split) {
                    acc[k] = loop.make(Op::Add, Ty::V128, {acc[k], other});
                    acc[k]->mem = Ty::I32;
                }
                // Fold completed blocks before opening more accumulators.
                // LD1 needs a consecutive group of four registers.
                if (stream_first && k == 1) lo = reduce_pair(loop, acc[0], acc[1]);
            }
            if (!lo) lo = reduce_pair(loop, acc[0], acc[1]);
            results[j / 4] = reduce_pair(loop, lo, reduce_pair(loop, acc[2], acc[3]));
        }
        if (!immediate && !halves)
            for (int i = 0; i < group / 4; ++i)
                loop.store(Ty::V128, loop.offset(out, 16 * i), results[i])->set_align(1);
        if (!halves) {
            if (!stream_first) pa = loop.offset(a, group * stride);
            pb = loop.offset(b, group * stride);
            next = loop.offset(out, 4 * group);
        }
        add_operand(a, pa);
        add_operand(b, pb);
        add_operand(out, next);
        IRBuilder latch(f, last);
        if (halves) {
            Inst* remain = latch.make(Op::Sub, Ty::I32, {left, latch.constant(Ty::I32, group)});
            add_operand(left, remain);
            latch.end(latch.cmp(Op::Ne, remain, latch.constant(Ty::I32, 0)), wide, tail);
        } else latch.end(latch.cmp(Op::Ne, next, limit), wide, tail);
        tail->preds = {last};
        if (halves) partial->preds = {wide};
        if (large || long_sad) {
            short_run->preds = {head};
            rest.branch(rest.cmp(Op::Ult, end, c.bound), fallback, c.exit);
            if (halves) {
                dot_tail(f, short_run, fallback, end, next, second);
                partial_half(f, partial, a, b, out);
                // The single branch at a split exit forwards to the
                // common continuation. Align the actual target so a
                // short run can return in one fetch group.
                if (c.exit->insts.size() == 1 && c.exit->succs.size() == 1)
                    c.exit->succs[0]->align_loop32 = true;
            } else sad_quartets(f, fallback, end, limit, ones);
            return;
        }
        rest.branch(rest.cmp(Op::Ult, end, c.bound), c.body, c.exit);
        add_operand(c.iv, end);
    }
};

inline void lower(const Module& m, Function& f) {
    if (f.blocks.size() < 3) return;
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        if (b->preds.size() != 2 || b->succs.size() != 2 || b->succs[0] != b) continue;
        Window w;
        Dots d;
        if (w.match(b)) {
            Differences diffs;
            if (diffs.match(f, w)) diffs.emit(f, w);
            else w.emit(f);
        } else if (d.match(m, f, b)) d.emit(f);
        else continue;
        compute_rpo(f);
        compute_dominators(f);
        if (verify_enabled()) {
            verify(f);
            verify_dominance(f, "byte windows");
        }
    }
}
} // namespace Ftl::Backend::ByteWindows
