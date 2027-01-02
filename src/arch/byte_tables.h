// MIT License, see LICENSE
#pragma once

#include "arch/rgba.h"
#include "ir/passes.h"

namespace Ftl::Backend::ByteTables {
using namespace IR;
using WordLoops::rhs;

inline bool byte(Inst* v) { return v->op == Op::Load && v->ty == Ty::I32 && v->mem == Ty::I8 && !v->mem_signed; }

inline Inst* lookup(const Module& m, Function& f, IRBuilder& ib, Inst* key, const u8* data) {
    Inst* base = ib.make(Op::GlobalAddr, Ty::I64);
    set_imm(base, pool_constant(m, f, data, 256));
    Inst* addr = ib.make(Op::Add, Ty::I64, {base, ib.make(Op::ZExt, Ty::I64, {key})});
    return ib.load(Ty::I32, Ty::I8, addr);
}

inline const u8* constant_bytes(const Module& m, Inst* base, usize n) {
    if (base->op != Op::GlobalAddr || usize(base->imm) >= m.written_globals.size() || m.written_globals[base->imm])
        return nullptr;
    const Global& gl = m.globals[base->imm];
    if (gl.tls || !gl.relocs.empty() || gl.zero || gl.data.size() < n || gl.size < n) return nullptr;
    return gl.data.data();
}

// A bitmap selects either the input byte or a prefix followed by two
// digit lookups. Both arms advance the input once and test the same end.
struct Expansion {
    Block *pre, *head, *triple, *single;
    Inst *src, *dst, *iv, *cursor, *bound = nullptr;
    const u8* digits;
    u8 prefix;

    static Inst* subscript(Inst* addr) {
        if (addr->op != Op::Add || addr->ty != Ty::I64 || addr->ops[1]->op != Op::ZExt) return nullptr;
        return addr->ops[1]->ops[0];
    }

    bool invariant(Inst* x) const {
        return x->block != head && x->block != triple && x->block != single;
    }

    bool latch(Block* b, int step) {
        if (b->preds.size() != 1 || b->preds[0] != head || b->terminator()->op != Op::CondBr ||
            b->succs[0] != head || b->count_leading(Op::Phi)) return false;
        int k = head->preds[0] == b ? 0 : head->preds[1] == b ? 1 : 2;
        if (head->preds[k] != b) return false;
        Inst *next = iv->ops[k], *advance = cursor->ops[k], *test = b->terminator()->ops[0];
        if (!rhs(next, Op::Add, 1) || next->ops[0] != iv || !rhs(advance, Op::Add, step) ||
            advance->ops[0] != cursor || test->op != Op::Ult || test->ops[0] != next) return false;
        if (bound && bound != test->ops[1]) return false;
        bound = test->ops[1];
        return invariant(bound);
    }

    bool write(Inst* i, int offset) const {
        if (i->op != Op::Store || i->mem != Ty::I8) return false;
        Inst* idx = subscript(i->ops[0]);
        if (!idx || i->ops[0]->ops[0] != dst) return false;
        return offset ? rhs(idx, Op::Add, offset) && idx->ops[0] == cursor : idx == cursor;
    }

    bool match(const Module& m, Block* b, Inst* key, Inst* bits) {
        head = b;
        triple = b->succs[0];
        single = b->succs[1];
        if (b->preds.size() != 3 || b->count_leading(Op::Phi) != 2 || triple == single) return false;
        iv = subscript(key->ops[0]);
        if (iv != b->insts[0] && iv != b->insts[1]) return false;
        cursor = b->insts[iv == b->insts[0] ? 1 : 0];
        if (iv->ty != Ty::I32 || cursor->ty != Ty::I32 || !latch(triple, 3) || !latch(single, 1)) return false;
        pre = nullptr;
        for (int k = 0; k < 3; ++k) {
            Block* p = b->preds[k];
            if (p == triple || p == single) continue;
            if (p->terminator()->op != Op::Br || !iv->ops[k]->is_const(0) || !cursor->ops[k]->is_const(0))
                return false;
            pre = p;
        }
        if (!pre) return false;
        // Account for every memory operation, including the order of stores.
        for (Inst* i : head->insts)
            if (i != key && i != bits && i != iv && i != cursor && i != head->terminator() && !is_pure(i->op))
                return false;
        Inst* copy = nullptr;
        for (Inst* i : single->insts) {
            if (is_pure(i->op) || i == single->terminator()) continue;
            if (copy || i->op != Op::Store) return false;
            copy = i;
        }
        if (!copy || !subscript(copy->ops[0]) || copy->ops[1] != key) return false;
        src = key->ops[0]->ops[0];
        dst = copy->ops[0]->ops[0];
        if (!invariant(src) || !invariant(dst) || !write(copy, 0)) return false;
        Vec<Inst*> ops;
        for (Inst* i : triple->insts)
            if (i != triple->terminator() && !is_pure(i->op)) ops.push_back(i);
        if (ops.size() != 5 || !write(ops[0], 0) || !ops[0]->ops[1]->is_const() ||
            !byte(ops[1]) || !write(ops[2], 1) || ops[2]->ops[1] != ops[1] ||
            !byte(ops[3]) || !write(ops[4], 2) || ops[4]->ops[1] != ops[3]) return false;
        Inst *hi = subscript(ops[1]->ops[0]), *lo = subscript(ops[3]->ops[0]);
        if (!hi || !lo || !rhs(hi, Op::Shr, 4) || hi->ops[0] != key || !rhs(lo, Op::And, 15) ||
            lo->ops[0] != key || ops[1]->ops[0]->ops[0] != ops[3]->ops[0]->ops[0]) return false;
        digits = constant_bytes(m, ops[1]->ops[0]->ops[0], 16);
        prefix = u8(ops[0]->ops[1]->imm);
        return digits != nullptr;
    }

    // Factor the bitmap into at most eight distinct nonempty rows.
    // Two nibble lookups and a bit test then classify 16 inputs at once.
    static bool factor(const u8* member, u8* rows, u8* cols) {
        u16 patterns[8]{};
        int count = 0;
        for (int h = 0; h < 16; ++h) {
            u16 pattern = 0;
            for (int l = 0; l < 16; ++l)
                if (member[16 * h + l]) pattern |= u16(1 << l);
            if (!pattern) continue;
            int k = 0;
            while (k < count && patterns[k] != pattern) ++k;
            if (k == 8) return false;
            if (k == count) patterns[count++] = pattern;
            rows[h] = u8(1 << k);
            for (int l = 0; l < 16; ++l)
                if (pattern & (1 << l)) cols[l] |= rows[h];
        }
        return true;
    }

    void emit_neon(const Module& m, Function& f, Block* entry, Block* wide, Inst* n,
                   Inst* j, Inst* pos, const u8* rows, const u8* cols) {
        using namespace WordLoops;
        // TBL indices for eight digit pairs followed by eight
        // literals/prefixes in a second register. The last unused lane holds the size.
        u8 data[256][32]{};
        for (int mask = 0; mask < 256; ++mask) {
            int len = 0;
            for (int i = 0; i < 8; ++i) {
                data[mask][len++] = u8(16 + i);
                if (mask & (1 << i)) {
                    data[mask][len++] = u8(2 * i);
                    data[mask][len++] = u8(1 + 2 * i);
                }
            }
            data[mask][31] = u8(len);
        }
        Block* fast = f.new_block();
        IRBuilder test(f, entry), loop(f, fast);
        Inst* control = test.make(Op::GlobalAddr, Ty::I64);
        set_imm(control, pool_constant(m, f, &data[0][0], sizeof data));
        // Two stores write 32 bytes per group of eight. Leave at least
        // 24 inputs to overwrite the worst-case excess of the final group.
        Inst* limit = test.make(Op::And, Ty::I64, {test.offset(n, -24), test.constant(Ty::I64, -16)});
        Inst* stop = plus(test, src, limit);
        auto constant = [&](const u8* bytes) {
            Inst* v = test.make(Op::VConst, Ty::V128);
            v->imm = pool_constant(m, f, bytes, 16);
            return v;
        };
        u8 weights[16], prefixes[16], low[16];
        for (int i = 0; i < 16; ++i) {
            weights[i] = u8(1 << (i & 7));
            prefixes[i] = prefix;
            low[i] = 15;
        }
        Inst *r = constant(rows), *c = constant(cols), *hex = constant(digits);
        Inst *bits = constant(weights), *lead = constant(prefixes), *nibble = constant(low);
        test.end(test.cmp(Op::Uge, bound, test.constant(Ty::I32, 40)), fast, wide);
        fast->preds = {entry, fast};
        Inst* p = loop.make(Op::Phi, Ty::I64, {src});
        Inst* dstp = loop.make(Op::Phi, Ty::I64, {dst});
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
        auto lane = [&](Inst* x, int k) {
            Inst* v = loop.make(Op::VToInt, Ty::I32, {x});
            v->imm = i64(VToIntKind::Extract) | k << 8 | 1 << 16;
            return loop.make(Op::ZExt, Ty::I64, {v});
        };
        auto load = [&](Inst* addr) {
            Inst* v = loop.load(Ty::V128, Ty::V128, addr);
            v->set_align(1);
            return v;
        };
        Inst* x = load(p);
        Inst* lo = logic(Op::And, x, nibble);
        Inst* hi = logic(Op::Shr, x, loop.constant(Ty::I32, 4));
        Inst* mask = vec(neon_vop(false, 0, neon_eq), {vec(neon_tbl1, {r, hi}), vec(neon_tbl1, {c, lo})});
        Inst* packed = logic(Op::And, mask, bits);
        for (int i = 0; i < 3; ++i) packed = vec(neon_vop(false, 0, 23), {packed, packed});
        Inst* indices[2][2];
        for (int h = 0; h < 2; ++h) {
            Inst* off = loop.make(Op::Shl, Ty::I64, {lane(packed, h), loop.constant(Ty::I64, 5)});
            Inst* addr = plus(loop, control, off);
            indices[h][0] = load(addr);
            indices[h][1] = load(loop.offset(addr, 16));
        }
        Inst* first = vec(neon_vop(true, 1, 3) | 1 << vop_map_shift, {mask, lead, x});
        Inst *a = vec(neon_tbl1, {hex, hi}), *b = vec(neon_tbl1, {hex, lo});
        Inst* out = dstp;
        for (int h = 0; h < 2; ++h) {
            Inst* pairs = vec(neon_vop_permute(0, h ? 7 : 3), {a, b});
            if (h) first = vec(neon_vop_dup_lane(3, 1), {first});
            Inst* v0 = vec(neon_tbl2, {pairs, first, indices[h][0]});
            Inst* v1 = vec(neon_tbl2, {pairs, first, indices[h][1]});
            loop.store(Ty::V128, out, v0)->set_align(1);
            loop.store(Ty::V128, loop.offset(out, 16), v1)->set_align(1);
            out = plus(loop, out, lane(indices[h][1], 15));
        }
        Inst* next = loop.offset(p, 16);
        add_operand(p, next);
        add_operand(dstp, out);
        loop.end(loop.cmp(Op::Ne, next, stop), fast, wide);
        wide->preds.push_back(fast);
        add_operand(j, next);
        add_operand(pos, out);
    }

    // A whole vector can finish the loop when the only live result is
    // the cursor after the last store, from either original latch.
    Inst* final_cursor(Function& f) const {
        Block* exit = triple->succs[1];
        if (single->succs[1] != exit || exit == head || exit == triple || exit == single ||
            exit->count_leading(Op::Phi) != 1) return nullptr;
        Inst* phi = exit->insts[0];
        for (Block* b : {single, triple})
            if (phi->ops[pred_index(exit, b)] != cursor->ops[pred_index(head, b)]) return nullptr;
        for (Inst* i : insts_of(f)) {
            if (i->block == head || i->block == single || i->block == triple) continue;
            for (usize k = 0; k < i->ops.size(); ++k) {
                if (invariant(i->ops[k])) continue;
                if (i != phi || (exit->preds[k] != triple && exit->preds[k] != single)) return nullptr;
            }
        }
        return phi;
    }

    void emit_compress(const Module& m, Function& f, Block* entry, Block* wide, Inst* n, const u8* member) {
        // A 64-entry lookup indexed by the low six bits stores one
        // membership bit per quarter of the byte alphabet. Repeated
        // bit and digit tables ignore adjacent bits from word shifts.
        u8 data[4][64]{}, selectors[3][64]{};
        for (int i = 0; i < 256; ++i)
            if (member[i]) data[0][i & 63] |= u8(1 << (i >> 6));
        for (int i = 0; i < 64; ++i) {
            data[1][i] = u8(1 << (i & 3));
            data[2][i] = digits[i & 15];
            data[3][i] = prefix;
            // The six low bits name the original byte. Bit 6 selects
            // the high digit in VPERMI2B. Bit 7 forces a literal/prefix
            // into the keep mask and is ignored by both byte permutes.
            for (int h = 0; h < 3; ++h) {
                int j = 64 * h + i;
                selectors[h][i] = u8(j / 3 + (j % 3 == 0 ? 128 : j % 3 == 1 ? 64 : 0));
            }
        }
        Block *setup = f.new_block(), *fast = f.new_block(), *finish = f.new_block();
        IRBuilder test(f, entry), loop(f, fast), rest(f, finish);
        Inst* addr = test.make(Op::GlobalAddr, Ty::I64);
        set_imm(addr, m.avx_vnni_flag);
        Inst* features = test.load(Ty::I32, Ty::I32, addr);
        Inst* enabled = test.make(Op::And, Ty::I32, {features, test.constant(Ty::I32, 2)});
        // Otherwise retain a scalar iteration to compute all live values.
        Inst* result = final_cursor(f);
        Inst* count = result ? n : test.offset(n, -1);
        Inst* limit = test.make(Op::And, Ty::I64, {count, test.constant(Ty::I64, -64)});
        Inst* stop = WordLoops::plus(test, src, limit);
        Inst* use = test.cmp(Op::Ne, enabled, test.constant(Ty::I32, 0));
        Inst* enough = test.cmp(Op::Ne, limit, test.constant(Ty::I64, 0));
        test.end(test.make(Op::And, Ty::I32, {use, enough}), setup, wide);
        setup->preds = {entry};
        IRBuilder start(f, setup);
        Inst* table = start.make(Op::GlobalAddr, Ty::I64);
        set_imm(table, pool_constant(m, f, &data[0][0], sizeof data));
        Inst* index = start.make(Op::GlobalAddr, Ty::I64);
        set_imm(index, pool_constant(m, f, &selectors[0][0], sizeof selectors));
        start.make(Op::VMem, Ty::None, {table, index})->imm = x86_vmem_expand_setup;
        start.end(nullptr, fast);
        fast->preds = {setup, fast};
        Inst* p = loop.make(Op::Phi, Ty::I64, {src});
        Inst* out = loop.make(Op::Phi, Ty::I64, {dst});
        Inst* next = loop.make(Op::VMem, Ty::I64, {p, out});
        next->imm = x86_vmem_expand;
        Inst* end = loop.offset(p, 64);
        add_operand(p, end);
        add_operand(out, next);
        loop.end(loop.cmp(Op::Ne, end, stop), fast, finish);
        finish->preds = {fast};
        Inst* len = rest.make(Op::Sub, Ty::I64, {next, dst});
        add_operand(iv, rest.make(Op::Trunc, Ty::I32, {limit}));
        Inst* size = rest.make(Op::Trunc, Ty::I32, {len});
        add_operand(cursor, size);
        if (result) {
            add_operand(result, size);
            rest.branch(rest.cmp(Op::Ne, limit, n), head, result->block);
        } else rest.branch(nullptr, head);
    }

    void emit(const Module& m, Function& f, const u8* member) {
        using namespace WordLoops;
        u8 packed[256][4];
        for (int k = 0; k < 256; ++k) {
            packed[k][0] = member[k] ? prefix : u8(k);
            packed[k][1] = digits[k >> 4];
            packed[k][2] = digits[k & 15];
            packed[k][3] = member[k] ? 3 : 1;
        }
        // Every remaining input produces at least one byte. Leave three
        // or more scalar iterations to overwrite all extra store bytes.
        constexpr int width = 8;
        constexpr int step = target_is_x64 ? 32 : width;
        Block* wide = f.new_block();
        pre->take_last();
        IRBuilder init(f, pre), loop(f, wide);
        Inst* table = init.make(Op::GlobalAddr, Ty::I64);
        set_imm(table, pool_constant(m, f, &packed[0][0], sizeof packed));
        Inst* n = init.make(Op::ZExt, Ty::I64, {bound});
        Inst* span = init.make(Op::Mul, Ty::I64, {n, init.constant(Ty::I64, 3)});
        Inst* safe = separate(init, src, n, dst, span);
        auto enough = init.cmp(Op::Uge, bound, init.constant(Ty::I32, step + 3));
        auto fits = init.cmp(Op::Ule, bound, init.constant(Ty::I32, 0x55555555));
        safe = init.make(Op::And, Ty::I32, {safe, init.make(Op::And, Ty::I32, {fits, enough})});
        Inst* limit = init.make(Op::And, Ty::I64, {init.offset(n, -3), init.constant(Ty::I64, -step)});
        // Use running pointers for base-only stores. The bounds above
        // guarantee that the final output distance still fits in 32 bits.
        Inst* stop = plus(init, src, limit);
        Inst* done = init.make(Op::Trunc, Ty::I32, {limit});
        Block* entry = pre;
        if constexpr (target_is_x64) {
            if (m.dispatch_compress && !f.no_popcnt && private_zmm_bank(m, f)) {
                entry = f.new_block();
                init.end(safe, entry, head);
                entry->preds = {pre};
                emit_compress(m, f, entry, wide, n, member);
            }
        }
        u8 rows[16]{}, cols[16]{};
        if constexpr (target_os_macos && !target_is_x64) {
            if (factor(member, rows, cols)) {
                entry = f.new_block();
                init.end(safe, entry, head);
                entry->preds = {pre};
            }
        }
        if (entry == pre) init.end(safe, wide, head);
        wide->preds = {entry};
        Inst* j = loop.make(Op::Phi, Ty::I64, {src});
        Inst* pos = loop.make(Op::Phi, Ty::I64, {dst});
        if constexpr (target_os_macos && !target_is_x64)
            if (entry != pre) emit_neon(m, f, entry, wide, n, j, pos, rows, cols);
        wide->preds.push_back(wide);
        Inst* out = pos;
        Inst* shift = loop.constant(Ty::I64, 24);
        auto store = [&](Inst* index, Inst* word) {
            loop.store(Ty::I32, index, word)->set_align(1);
        };
        // With a seven-bit last digit, each low 24-bit payload is
        // below 2^23. Adding two cannot carry into their length byte.
        bool no_carry = true;
        for (int k = 0; k < 16; ++k) no_carry &= digits[k] < 128;
        // Issue eight independent table lookups before consuming their
        // lengths. Keep separate zero-extending byte loads on x64.
        for (int block = 0; block < step; block += width) {
            Inst* words[width];
            Inst* input = nullptr;
            if constexpr (!target_is_x64) {
                input = loop.load(Ty::I64, Ty::I64, loop.offset(j, block));
                input->set_align(1);
            }
            for (int k = 0; k < width; ++k) {
                Inst* offset;
                if constexpr (target_is_x64) {
                    Inst* x = loop.load(Ty::I32, Ty::I8, loop.offset(j, block + k));
                    offset = bytes(loop, x);
                } else {
                    // Extract all eight table indices directly from one register.
                    // Keep the index wide through the scaled address so UBFX
                    // can feed LDR without a truncation or a high-half shift.
                    Inst* x = input;
                    if (k) x = loop.make(Op::Shr, Ty::I64, {x, loop.constant(Ty::I64, k * 8)});
                    if (k != 7) x = loop.make(Op::And, Ty::I64, {x, loop.constant(Ty::I64, 255)});
                    offset = loop.make(Op::Shl, Ty::I64, {x, loop.constant(Ty::I64, 2)});
                }
                words[k] = loop.load(Ty::I32, Ty::I32, plus(loop, table, offset));
            }
            for (int k = 0; k < width; k += 2) {
                auto length = [&](Inst* v) {
                    v = loop.make(Op::ZExt, Ty::I64, {v});
                    return loop.make(Op::Shr, Ty::I64, {v, shift});
                };
                // Shift the first word after its store on x64 so the
                // destructive shift can reuse the same register.
                Inst* a = target_is_x64 && no_carry ? nullptr : length(words[k]);
                Inst* both;
                if (no_carry) {
                    Inst* sum = loop.make(Op::Add, Ty::I32, {words[k], words[k + 1]});
                    both = length(sum);
                } else {
                    Inst* b = length(words[k + 1]);
                    both = loop.make(Op::Add, Ty::I64, {a, b});
                }
                if constexpr (target_is_x64) {
                    store(out, words[k]);
                    if (!a) a = length(words[k]);
                }
                Inst* second = loop.make(Op::Add, Ty::I64, {out, a});
                if constexpr (!target_is_x64) store(out, words[k]);
                store(second, words[k + 1]);
                out = loop.make(Op::Add, Ty::I64, {out, both});
            }
        }
        Inst* next = loop.offset(j, step);
        add_operand(j, next);
        add_operand(pos, out);
        Block* finish = f.new_block();
        loop.end(loop.cmp(Op::Ne, next, stop), wide, finish);
        {
            finish->preds = {wide};
            IRBuilder rest(f, finish);
            Inst* distance = rest.make(Op::Sub, Ty::I64, {out, dst});
            out = rest.make(Op::Trunc, Ty::I32, {distance});
            rest.end(nullptr, head);
        }
        head->preds.push_back(finish);
        add_operand(iv, done);
        add_operand(cursor, out);
    }
};

// Replace (bits[x >> 5] & (1u << (x & 31))) != 0 with a pooled
// byte predicate. Only the boolean result is interchangeable.
inline Inst* bitmap(const Module& m, Function& f, Inst* test) {
    Inst* bits = rhs(test, Op::Ne, 0) ? test->ops[0] : test;
    if (bits->op != Op::And || bits->ty != Ty::I32) return nullptr;
    Inst *load = bits->ops[0], *mask = bits->ops[1];
    // FTLC also canonicalizes a one-bit membership test to (word >> key) & 1.
    // The target masks variable i32 shift counts to five bits.
    Inst* key = nullptr;
    if (mask->is_const(1) && load->op == Op::Shr && load->ty == Ty::I32) {
        key = load->ops[1];
        if (rhs(key, Op::And, 31)) key = key->ops[0];
        load = load->ops[0];
    } else if (mask->op == Op::Shl && mask->ops[0]->is_const(1) && rhs(mask->ops[1], Op::And, 31)) {
        key = mask->ops[1]->ops[0];
    } else {
        return nullptr;
    }
    if (load->op != Op::Load || load->mem != Ty::I32 || load->ty != Ty::I32) return nullptr;
    Inst* idx = WordLoops::index_of(load->ops[0]);
    if (!byte(key) || !idx || !rhs(idx, Op::Shr, 5) || idx->ops[0] != key) return nullptr;
    Inst* base = load->ops[0]->ops[0];
    const u8* data = constant_bytes(m, base, 32);
    if (!data) return nullptr;
    u8 table[256];
    for (int k = 0; k < 256; ++k) table[k] = (data[k / 8] >> (k & 7)) & 1;
#if defined(FTL_ARCH_A64) || defined(FTL_OS_WINDOWS)
    Expansion plan{};
    if (plan.match(m, test->block, key, load)) plan.emit(m, f, table);
#endif
    auto ib = IRBuilder(f).before(test);
    return lookup(m, f, ib, key, table);
}

// A guarded increasing loop finishes with next == bound. We can bypass
// the scalar tail only if every escaping definition is accounted for on
// the new exit edge. Other loops still use the ordinary grouped path.
inline bool can_finish(Function& f, const CountedLoop& c, Inst* update) {
    if (!entry_decides(c.pre, true, [&](const Inst* g, bool taken) {
            return g->op == (taken ? Op::Ult : Op::Uge) && g->ops[0] == c.start && g->ops[1] == c.bound ? 1 : -1;
        }))
        return false;
    usize edge = pred_index(c.exit, c.body);
    for (Inst* i : insts_of(f)) {
        if (i->block == c.body) continue;
        for (usize k = 0; k < i->ops.size(); ++k) {
            Inst* v = i->ops[k];
            if (v->block != c.body) continue;
            if (i->block != c.exit || i->op != Op::Phi || k != edge || (v != c.next && v != update)) return false;
        }
    }
    return true;
}

// Four independent weighted byte lookups replace four serial polynomial
// updates. Only use this when each contribution fits in one unsigned word.
inline void group(const Module& m, Function& f, const CountedLoop& c, Inst* x, Inst* acc, i64 factor, const u8* map) {
    if (c.pre->terminator()->op != Op::Br || c.body->in_handler || c.cmp->op != Op::Ult || c.step != 1 ||
        c.iv->ty != Ty::I32 || factor < 2 || factor > 255)
        return;
    Inst* addr = x->ops[0];
    if (addr->op != Op::Add || addr->ty != Ty::I64 || addr->ops[0]->block == c.body || addr->ops[1]->op != Op::ZExt ||
        addr->ops[1]->ops[0] != c.iv)
        return;
    for (Inst* i : c.body->insts) {
        if (i == x || i == acc || i == c.iv || i == c.body->terminator()) continue;
        switch (i->op) {
        case Op::Const:
        case Op::ZExt:
        case Op::Add:
        case Op::Mul:
        case Op::Ule:
        case Op::Ult:
        case Op::Select:
            break;
        default:
            return;
        }
    }
    Inst* update = acc->ops[c.back_idx];
    bool finish = a64_tuned() && can_finish(f, c, update);
    Block* wide = f.new_block();
    c.pre->take_last();
    IRBuilder init(f, c.pre), vb(f, wide);
    Inst* four = init.constant(Ty::I32, 4);
    Inst* remaining = c.bound->op == Op::Add && c.bound->ops[0] == c.start && finish
                          ? c.bound->ops[1]
                          : init.make(Op::Sub, Ty::I32, {c.bound, c.start});
    Inst* safe = init.cmp(Op::Ugt, remaining, four);
    if (!finish) safe = init.make(Op::And, Ty::I32, {init.cmp(Op::Ugt, c.bound, c.start), safe});
    Inst* last = init.make(Op::Sub, Ty::I32, {c.bound, four});
    init.end(safe, wide, c.body);
    wide->preds = {c.pre, wide};
    Inst* pos = vb.make(Op::Phi, Ty::I32, {c.start});
    Inst* sum = vb.make(Op::Phi, Ty::I64, {acc->ops[c.pre_idx]});

    // Share the four bases between the loop and the final window. The
    // unweighted contribution can reuse the scalar byte table on ARM64.
    Inst* bases[4] = {};
    u32 powers[5] = {1};
    for (int k = 1; k <= 4; ++k) powers[k] = u32(powers[k - 1] * factor);
    auto step = [&](IRBuilder& ib, Inst* at, Inst* h, Inst* count) {
        Inst* p = WordLoops::plus(ib, addr->ops[0], ib.make(Op::ZExt, Ty::I64, {at}));
        Inst* word = finish ? ib.load(Ty::I32, Ty::I32, p) : nullptr;
        if (word) word->set_align(1);
        Inst* terms[4];
        for (int j = 3; j >= 0; --j) {
            int k = 3 - j;
            bool small = finish && k == 0;
            if (!bases[j]) {
                Inst* base = finish ? init.before_terminator(c.pre).make(Op::GlobalAddr, Ty::I64)
                                    : ib.make(Op::GlobalAddr, Ty::I64);
                u32 table[256];
                for (int t = 0; t < 256; ++t) table[t] = map[t] * powers[k];
                set_imm(base, small ? pool_constant(m, f, map, 256)
                                    : pool_constant(m, f, reinterpret_cast<const u8*>(table), sizeof(table)));
                bases[j] = base;
            }
            Inst* ch;
            if (word) {
                Inst* bits = ib.make(Op::Shr, Ty::I32, {word, ib.constant(Ty::I32, j * 8)});
                ch = ib.make(Op::And, Ty::I32, {bits, ib.constant(Ty::I32, 255)});
            } else {
                ch = ib.load(Ty::I32, Ty::I8, ib.offset(p, j));
            }
            Inst* index = small ? ib.make(Op::ZExt, Ty::I64, {ch}) : WordLoops::bytes(ib, ch);
            Inst* value = ib.load(Ty::I32, small ? Ty::I8 : Ty::I32, WordLoops::plus(ib, bases[j], index));
            value->set_align(1);
            Inst* term = ib.make(Op::ZExt, Ty::I64, {value});
            if (count && k)
                term = ib.select(ib.cmp(Op::Ugt, count, ib.constant(Ty::I32, k)), term, ib.constant(Ty::I64, 0));
            terms[j] = term;
        }
        Inst* scale;
        if (count) {
            Inst* base = ib.make(Op::GlobalAddr, Ty::I64);
            set_imm(base, pool_constant(m, f, reinterpret_cast<const u8*>(powers), sizeof(powers)));
            Inst* value = ib.load(Ty::I32, Ty::I32, WordLoops::plus(ib, base, WordLoops::bytes(ib, count)));
            value->set_align(1);
            scale = ib.make(Op::ZExt, Ty::I64, {value});
        } else {
            scale = ib.constant(Ty::I64, powers[4]);
        }
        auto add = [&](Inst* a, Inst* b) { return ib.make(Op::Add, Ty::I64, {a, b}); };
        Inst* product = ib.make(Op::Mul, Ty::I64, {h, scale});
        return add(product, add(add(terms[0], terms[1]), add(terms[2], terms[3])));
    };
    Inst* total = step(vb, pos, sum, nullptr);
    Inst* next = vb.make(Op::Add, Ty::I32, {pos, four});
    add_operand(pos, next);
    add_operand(sum, total);
    if (!finish) {
        vb.end(vb.cmp(Op::Ult, next, last), wide, c.body);
        // Retain one scalar iteration to define every original exit.
        c.body->preds.push_back(wide);
        add_operand(c.iv, next);
        add_operand(acc, total);
        return;
    }

    // next is in [bound - 4, bound). Reread only in-range bytes and
    // suppress contributions before next, including nonzero maps of 0.
    Block* tail = f.new_block();
    vb.end(vb.cmp(Op::Ult, next, last), wide, tail);
    tail->preds = {wide};
    IRBuilder end(f, tail);
    Inst* count = end.make(Op::Sub, Ty::I32, {c.bound, next});
    Inst* result = step(end, last, total, count);
    end.branch(nullptr, c.exit);
    usize edge = pred_index(c.exit, c.body);
    for (Inst* phi : c.exit->insts) {
        if (phi->op != Op::Phi) break;
        if (phi->ops[edge] == c.next) set_operand(phi, edge, c.bound);
        add_operand(phi, phi->ops[edge] == update ? result : phi->ops[edge]);
    }
}

// Byte range translation feeding a polynomial recurrence. The lookup
// returns exactly the same zero-extended value for all 256 inputs.
inline bool translate(const Module& m, Function& f, Block* b) {
    CountedLoop c;
    if (!counted_loop(b, c) || b->count_leading(Op::Phi) != 2) return false;
    Inst* acc = b->insts[b->insts[0] == c.iv ? 1 : 0];
    Inst* add = acc->ops[c.back_idx];
    if (acc->ty != Ty::I64 || add->op != Op::Add || add->block != b) return false;
    Inst *mul = add->ops[0], *ext = add->ops[1];
    if (mul->op != Op::Mul || mul->ops[0] != acc || !mul->ops[1]->is_const() || ext->op != Op::ZExt) return false;
    Inst* sel = ext->ops[0];
    if (sel->op != Op::Select || sel->ty != Ty::I32 || sel->block != b) return false;
    Inst *cmp = sel->ops[0], *shift = sel->ops[1], *x = sel->ops[2];
    if (!byte(x) || x->block != b || cmp->op != Op::Ule || !cmp->ops[1]->is_const() || shift->op != Op::Add ||
        shift->ops[0] != x || !shift->ops[1]->is_const())
        return false;
    Inst* bias = cmp->ops[0];
    if (bias->op != Op::Add || bias->ops[0] != x || !bias->ops[1]->is_const()) return false;
    u8 table[256];
    for (u32 k = 0; k < 256; ++k) {
        u32 v = k + (k + u32(bias->ops[1]->imm) <= u32(cmp->ops[1]->imm) ? u32(shift->ops[1]->imm) : 0);
        if (v > 255) return false;
        table[k] = u8(v);
    }
    if (target_os_windows || (target_has_neon && a64_tuned()))
        group(m, f, c, x, acc, mul->ops[1]->imm, table);
    auto ib = IRBuilder(f).before(sel);
    Replacer repl(f);
    repl.set(sel, lookup(m, f, ib, x, table));
    repl.apply(f);
    return true;
}

// Merge a low/high split when the output index is even (so +1 cannot
// wrap) and there is no intervening access. Both targets are little endian.
inline bool combine_halves(Block* b) {
    Inst* low = nullptr;
    for (Inst* i : b->insts) {
        if (is_pure(i->op)) continue;
        if (i->op != Op::Store || i->mem != Ty::I32 || i->ops[1]->op != Op::Trunc) {
            low = nullptr;
            continue;
        }
        Inst* idx = WordLoops::index_of(i->ops[0]);
        Inst* v = i->ops[1]->ops[0];
        if (low && idx && rhs(idx, Op::Add, 1) && WordLoops::index_of(low->ops[0]) == idx->ops[0] &&
            i->ops[0]->ops[0] == low->ops[0]->ops[0] && rhs(v, Op::Shr, 32) && v->ops[0] == low->ops[1]->ops[0] &&
            v->ty == Ty::I64) {
            low->mem = Ty::I64;
            low->tbaa = 0;
            set_operand(low, 1, v->ops[0]);
            b->erase_inst(i);
            return true;
        }
        low = idx && rhs(idx, Op::Shl, 1) ? i : nullptr;
    }
    return false;
}

inline void lower(const Module& m, Function& f) {
    bool changed = false;
    auto blocks = f.blocks;
    for (Block* b : blocks) {
        if (b->terminator()->op != Op::CondBr) continue;
        Inst* test = b->terminator()->ops[0];
        if (Inst* member = test->block == b ? bitmap(m, f, test) : nullptr) {
            set_operand(b->terminator(), 0, member);
            changed = true;
        }
        if (translate(m, f, b)) {
            combine_halves(b->succs[1]);
            changed = true;
        }
    }
    if (changed) {
        if (blocks.size() != f.blocks.size()) {
            f.cfg_changed();
            compute_rpo(f);
            compute_dominators(f);
            if (verify_enabled()) {
                verify(f);
                verify_dominance(f, "byte table loops");
            }
        }
        eliminate_dead_code(f);
    }
}
} // namespace Ftl::Backend::ByteTables
