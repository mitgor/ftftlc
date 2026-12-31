// MIT License, see LICENSE
// Experimental ILP32 freestanding integer path. The machine selector is
// LLVM's target backend. This exporter consumes live typed FTLC IR, not dumps.
#include "arch/a64/bit_window.h"
#include "arch/a64/crc32.h"
#include "arch/a64/field_tails.h"
#include "arch/a64/select_table.h"
#include "arch/ia32/byte_or.h"
#include "arch/ia32/shifts.h"
#include "arch/ia32/ranges.h"
#include "arch/mcu/address.h"
#include "arch/mcu/append.h"
#include "arch/mcu/rv32.h"
#include "arch/mcu/rv_words.h"
#include "arch/mcu/xt_words.h"
#include "arch/mcu/xtensa.h"
#include "arch/mcu/thumb.h"

namespace Ftl::Backend::IA32 {
using namespace IR;
static_assert(target_ptr_size == 4);

static String ty(Ty t) {
    if (t == Ty::None) return "void";
    if (t >= Ty::I8 && t <= Ty::I64) return "i" + std::to_string(8 * ty_size(t));
    fatal("ia32: integer types only");
}

static String val(const Inst *i) {
    if (i->is_const()) return std::to_string(i->imm);
    if (i->op == Op::Arg && i->ty == Ty::I32) return "%a" + std::to_string(i->imm);
    return "%v" + std::to_string(i->id);
}

static String block(const Block *b) { return "b" + std::to_string(b->id); }
static void line(const String &s) { std::puts(("  " + s).c_str()); }
static bool exported(const Function *f) {
    return !f->is_runtime && !f->fnptr_thunk && !f->name.starts_with("__ftl_") && !f->blocks.empty();
}

template <class T> static void data(const String &name, const Vec<T> &bytes) {
    String t = "i" + std::to_string(8 * sizeof(T));
    String s = name + " = private unnamed_addr constant [" + std::to_string(bytes.size()) + " x " + t + "] [";
    for (usize k = 0; k < bytes.size(); ++k)
        s += (k ? ", " : "") + t + " " + std::to_string(u32(bytes[k]));
    std::puts((s + "], align 16").c_str());
}

// Prove a unit-stride counted loop has exactly one effect and no live-outs.
// Evaluate the stored expression over its entire domain. Keep the writes
// to the original destination even when later reads alias it.
static Inst *initializer(Function &f, Block *b, Vec<u32> &rows) {
    using BitWindow::right;
    if (b->preds.size() != 2 || b->preds[1] != b || b->succs.size() != 2 || b->succs[0] != b ||
        b->terminator()->op != Op::CondBr || b->count_leading(Op::Phi) != 1)
        return nullptr;
    Inst *i = b->insts[0];
    Inst *test = b->terminator()->ops[0];
    if (i->ty != Ty::I32 || !i->ops[0]->is_const(0) || !right(i->ops[1], Op::Add, 1) || i->ops[1]->ops[0] != i ||
        test->op != Op::Ult || test->ops[0] != i->ops[1] || !test->ops[1]->is_const())
        return nullptr;
    i64 n = test->ops[1]->imm;
    if (n < 16 || n > 512 || i64(b->insts.size()) < 16) return nullptr;
    Inst *st = nullptr;
    for (Inst *u : b->insts) {
        switch (u->op) {
        case Op::Store:
            if (st || u->mem != Ty::I32) return nullptr;
            st = u;
            break;
        case Op::Phi:
        case Op::Const:
        case Op::CondBr:
        case Op::Add:
        case Op::Sub:
        case Op::And:
        case Op::Shr:
        case Op::Or:
        case Op::Shl:
        case Op::Xor:
        case Op::ZExt:
        case Op::Ult:
            break;
        default:
            return nullptr;
        }
    }
    if (!st || st->ops[0]->op != Op::Add || st->ops[0]->ty != Ty::I64) return nullptr;
    Inst *base = st->ops[0]->ops[0];
    Inst *scaled = st->ops[0]->ops[1];
    if (base->block == b || !right(scaled, Op::Shl, 2) || scaled->ops[0]->op != Op::ZExt ||
        scaled->ops[0]->ops[0] != i)
        return nullptr;
    for (Inst *u : insts_of(f))
        if (u->block != b)
            for (Inst *a : u->ops)
                if (a->block == b && !a->is_const()) return nullptr;
    for (u32 j = 0; j < u32(n); ++j) {
        SelectTable::Evaluator e{i, j, 512, true};
        rows.push_back(e.eval(st->ops[1]));
        if (!e.ok) return nullptr;
    }
    return base;
}

struct Writer {
    Function &f;
    int level;
    Vec<Pair<Vec<u32>, String>> &init_pool;
    Vec<Pair<Vec<u16>, String>> &pair_pool;
    template <class T> String pooled(Vec<Pair<Vec<T>, String>> &pool, const Vec<T> &bytes, String name) {
        for (auto &item : pool)
            if (item.first == bytes) return item.second;
        data(name, bytes);
        pool.push_back({bytes, name});
        return name;
    }
    String cpu;
    bool x86() const { return cpu == "i386" || cpu == "i486" || cpu == "pentium"; }
    bool reg_args(const Function *g) const {
        return x86_tuned() && !g->params.empty() && g->params.size() <= 3;
    }
    bool x86_tuned() const { return x86() && level != 15; }
    bool mcu() const { return !cpu.empty() && !x86(); }
    bool rbit() const { return cpu == "m4" || cpu.starts_with("m33"); }
    Vec<u16> pairs;
    Vec<Inst *> fused;
    Vec<u32> uses;
    String map;
    int serial = 0;
    String temp() { return "%t" + std::to_string(++serial); }

    bool thumb_tuned() const {
        return (cpu == "m0" || rbit()) && level >= 12 && level != 15;
    }
    bool rv_tuned() const { return cpu == "rv32imc" && level >= 16; }
    bool rv_fast() const { return rv_tuned() && level == 17; }
    bool rv_compact() const { return rv_tuned() && level != 17; }
    bool xt_tuned() const {
        return (cpu == "esp32" || cpu == "esp32s3") && level >= 12 && level != 15;
    }
    bool lx() const { return xt_tuned() && level >= 17; }
    bool lx_fast() const { return lx() && level == 17; }
    bool lx_compact() const { return lx() && level >= 18; }
    void extract(const String &dst, const String &x, unsigned start, unsigned width) {
        line(dst + " = call i32 asm \"extui $0, $1, " + std::to_string(start) + ", " +
             std::to_string(width) + "\", \"=a,a\"(i32 " + x + ")");
    }

    unsigned prefix_bits = 0;
    bool prefix_width = false;
    void pair_lookup(const String &dst, const String &key, Inst *arg) {
        if (!prefix_bits) return lookup(dst, map, "i16", key);
        String index = temp(), tail = temp(), base = temp(), rev = temp();
        String width = temp(), shift = temp(), offset = temp();
        // Split a masked field directly with two EXTUIs. Neither part
        // needs the intermediate mask when its high bit is known.
        unsigned bits = lx_compact() && arg->op == Op::And && arg->ops[1]->is_const()
                      ? std::bit_width(u32(arg->ops[1]->imm)) : 0;
        bool split = bits > prefix_bits && bits <= 9 && arg->ops[1]->is_const((1u << bits) - 1);
        if (split) {
            extract(index, val(arg->ops[0]), 0, prefix_bits);
            extract(tail, val(arg->ops[0]), prefix_bits, bits - prefix_bits);
        } else if (xt_tuned()) extract(index, key, 0, prefix_bits);
        else line(index + " = and i32 " + key + ", " + std::to_string((1u << prefix_bits) - 1));
        lookup(base, map, "i16", index);
        if (!split) line(tail + " = lshr i32 " + key + ", " + std::to_string(prefix_bits));
        if (rbit()) line(rev + " = call i32 @llvm.bitreverse.i32(i32 " + tail + ")");
        else lookup(rev, "@.rev", "i8", tail);
        if (prefix_width) width = "%prefix_width";
        line(width + " = lshr i32 " + base + ", 12");
        line(shift + " = sub i32 " + std::to_string((rbit() ? 32 : 8) + prefix_bits) + ", " + width);
        line(offset + " = lshr i32 " + rev + ", " + shift);
        line(dst + " = add i32 " + base + ", " + offset);
    }

    MCU::ForwardCopy copy{};
    // Only the forward, non-wrapping case can observe exclusively
    // earlier bytes. All other cases retain the exact scalar loop.
    void forward_copy(Block *b) {
        String mask = temp(), safe = temp(), nonzero = temp(), behind = temp(), both = temp(), ok = temp();
        line(mask + " = or i32 " + val(copy.index) + ", " + val(copy.count));
        line(safe + " = icmp ult i32 " + mask + ", 268435456");
        line(nonzero + " = icmp ne i32 " + val(copy.count) + ", 0");
        String less = temp();
        line(less + " = sub i32 " + val(copy.distance) + ", 1");
        line(behind + " = icmp ult i32 " + less + ", " + val(copy.index));
        line(both + " = and i1 " + safe + ", " + behind);
        line(ok + " = and i1 " + both + ", " + nonzero);
        line("br i1 " + ok + ", label %copy_fast, label %" + block(b->succs[0]));
        std::puts("copy_fast:");
        String base = temp(), dst = temp(), src = temp(), neg = temp(), pad = temp();
        line(base + " = trunc i64 " + val(copy.base) + " to i32");
        line(dst + " = add i32 " + base + ", " + val(copy.index));
        line(src + " = sub i32 " + dst + ", " + val(copy.distance));
        line("%copy_end = add i32 " + val(copy.index) + ", " + val(copy.count));
        // Restore the zero lanes of the last word. Even for a match
        // wholly inside a partially used word these were already zero.
        line(neg + " = sub i32 0, %copy_end");
        line(pad + " = and i32 " + neg + ", 3");
        if (lx()) {
            // Preserve each forward dependency, including a distance of
            // one. Keep LBEG in the first fetch word after the setup.
            line(temp() + " = call {i32,i32,i32,i32} asm sideeffect \"j 1f\\0A.p2align 2\\0A"
                 "1: mov.n $0, $4\\0Aloop $7, 2f\\0Al8ui $3, $1, 0\\0Aaddi.n $1, $1, 1\\0A"
                 "s8i $3, $0, 0\\0Aaddi.n $0, $0, 1\\0A2: beqz $2, 4f\\0Amovi.n $3, 0\\0A"
                 "3: s8i $3, $0, 0\\0Aaddi.n $0, $0, 1\\0Aaddi.n $2, $2, -1\\0Abnez $2, 3b\\0A4:\", "
                 "\"=&a,=&a,=&a,=&a,a,1,2,a,~{memory}\"(i32 " + dst + ", i32 " + src +
                 ", i32 " + pad + ", i32 " + val(copy.count) + ")");
        } else if (rv_tuned()) {
            // RV32IMC: sequential byte pairs preserve forward overlap for
            // all distances. The final partial word must have a zero suffix.
            String body = "li $3, 4; bltu $2, $3, 2f; 1: ";
            // Schedule pointer or count updates between each load and store.
            body += "lbu $3, 0($1); addi $2, $2, -4; sb $3, 0($0); "
                    "lbu $3, 1($1); addi $0, $0, 4; sb $3, -3($0); "
                    "lbu $3, 2($1); addi $1, $1, 4; sb $3, -2($0); "
                    "lbu $3, -1($1); sb $3, -1($0); "
                    "li $3, 4; bgeu $2, $3, 1b; beqz $2, 3f; ";
            body += "2: lbu $3, 0($1); addi $1, $1, 1; sb $3, 0($0); addi $0, $0, 1; "
                    "addi $2, $2, -1; bnez $2, 2b; 3: beqz $7, 5f; add $2, $0, $7; "
                    "4: sb zero, 0($0); addi $0, $0, 1; bne $0, $2, 4b; 5:";
            line(temp() + " = call {i32,i32,i32,i32} asm sideeffect \"" + body +
                 "\", \"=&r,=&r,=&r,=&r,0,1,2,r,~{memory}\"(i32 " + dst + ", i32 " + src +
                 ", i32 " + val(copy.count) + ", i32 " + pad + ")");
        } else line(temp() + " = call {i32,i32,i32} asm sideeffect \"rep movsb; movl $6, %ecx; rep stosb\", "
             "\"=&{di},=&{si},=&{cx},0,1,2,r,{ax},~{memory}\"(i32 " + dst + ", i32 " +
             src + ", i32 " + val(copy.count) + ", i32 " + pad + ", i32 0)");
        line("br label %" + block(copy.exit));
    }

    // DF is clear under i386 cdecl. The first pair was equal and
    // limit > 0. Account for the final unequal comparison even when
    // it exhausted ECX, by consuming ZF before modifying any flags.
    void scan_rest(const MCU::ByteScan &s, const String &limit, const String &incoming) {
        auto after = [&](Inst *v) {
            String p = temp(), q = temp();
            line(p + " = inttoptr i64 " + val(v) + " to ptr");
            line(q + " = getelementptr i8, ptr " + p + ", i32 1");
            return q;
        };
        String a = after(s.left), b = after(s.right), tuple = temp(), left = temp(), matched = temp();
        line(tuple + " = call {ptr,ptr,i32} asm sideeffect \"repe cmpsb; jne 1f; decl %ecx; 1:\", "
             "\"={si},={di},={cx},0,1,2,~{flags},~{memory}\"(ptr " + a + ", ptr " + b + ", i32 " + limit + ")");
        line(left + " = extractvalue {ptr,ptr,i32} " + tuple + ", 2");
        line(matched + " = sub i32 " + limit + ", " + left);
        line("br label %scan_exit");
        std::puts("scan_exit:");
        line(val(s.result) + " = phi i32 " + incoming + "[" + matched + ", %scan_pair]");
        line("br label %" + block(s.join));
    }

    // The wide block was constructed by IeeeCrc::bulk. Its only
    // outputs are the updated state and the next 8-byte index.
    Block *wide_crc = nullptr;
    void crc_loop(Block *b) {
        Inst *acc = b->insts[0], *idx = b->insts[1], *out = acc->ops[1];
        Inst *origin = out->ops[1]->ops[0]->ops[0];
        Inst *bound = b->terminator()->ops[0]->ops[1];
        String src = temp(), tuple = temp();
        line(src + " = inttoptr i64 " + val(origin) + " to ptr");
        if (rv_tuned() || lx()) {
            // Round the positive loop bound up to the same eight-byte
            // exit index. The guard guarantees bound <= UINT32_MAX-9.
            String plus = temp(), end = temp();
            line(plus + " = add i32 " + val(bound) + ", 7");
            line(val(idx->ops[1]) + " = and i32 " + plus + ", -8");
            if (lx()) {
                // Both words of each original bulk iteration are aligned.
                // Keep the address increment and shift in load delay slots.
                String words = temp();
                line(words + " = lshr i32 " + val(idx->ops[1]) + ", 2");
                if (slice_count() == 4) {
                    // Independent table accesses hide the load delays. Reduce
                    // the first two lanes while the third is outstanding.
                    String body = "j 1f\\0A.p2align 2\\0A1: mov.n $1, $6\\0Aloop $7, 2f\\0A"
                                  "l32i.n $2, $1, 0\\0Aaddi.n $1, $1, 4\\0Axor $0, $0, $2\\0A"
                                  "extui $2, $0, 0, 8\\0Aaddx4 $2, $2, $8\\0Al32i.n $2, $2, 0\\0A"
                                  "extui $3, $0, 8, 8\\0Aaddx4 $3, $3, $9\\0Al32i.n $3, $3, 0\\0A"
                                  "extui $4, $0, 16, 8\\0Aaddx4 $4, $4, $10\\0Al32i.n $4, $4, 0\\0A"
                                  "xor $2, $2, $3\\0Aextui $0, $0, 24, 8\\0Aaddx4 $0, $0, $11\\0A"
                                  "l32i.n $0, $0, 0\\0Axor $2, $2, $4\\0Axor $0, $0, $2\\0A2:";
                    line(tuple + " = call {i32,ptr,i32,i32,i32} asm sideeffect \"" + body +
                         "\", \"=&a,=&a,=&a,=&a,=&a,0,a,a,a,a,a,a,~{memory}\"(i32 " + val(acc->ops[0]) +
                         ", ptr " + src + ", i32 " + words + ", ptr " + slices[3] + ", ptr " +
                         slices[2] + ", ptr " + slices[1] + ", ptr " + slices[0] + ")");
                    line(val(out) + " = extractvalue {i32,ptr,i32,i32,i32} " + tuple + ", 0");
                    return line("br label %" + block(b->succs[1]));
                }
                String body = "j 1f\\0A.p2align 2\\0A1: mov.n $1, $4\\0Aloop $5, 2f\\0A"
                              "l32i.n $2, $1, 0\\0Aaddi.n $1, $1, 4\\0Axor $0, $0, $2\\0A";
                for (int j = 0; j < 4; ++j)
                    body += "extui $2, $0, 0, 8\\0Aaddx4 $2, $2, $6\\0Al32i.n $2, $2, 0\\0A"
                            "srli $0, $0, 8\\0Axor $0, $0, $2\\0A";
                line(tuple + " = call {i32,ptr,i32} asm sideeffect \"" + body + "2:\", "
                     "\"=&a,=&a,=&a,0,a,a,a,~{memory}\"(i32 " + val(acc->ops[0]) +
                     ", ptr " + src + ", i32 " + words + ", ptr " + slices[0] + ")");
                line(val(out) + " = extractvalue {i32,ptr,i32} " + tuple + ", 0");
                return line("br label %" + block(b->succs[1]));
            }
            line(end + " = getelementptr i8, ptr " + src + ", i32 " + val(idx->ops[1]));
            String body = "1: lw $2, 0($1); addi $1, $1, 4; xor $0, $0, $2; ";
            for (int j = 0; j < 4; ++j)
                body += "andi $2, $0, 255; slli $2, $2, 2; add $2, $2, $5; "
                        "lw $2, 0($2); srli $0, $0, 8; xor $0, $0, $2; ";
            body += "bne $1, $6, 1b";
            line(tuple + " = call {i32,ptr,i32} asm sideeffect \"" + body +
                 "\", \"=&r,=&r,=&r,0,1,r,r,~{memory}\"(i32 " + val(acc->ops[0]) +
                 ", ptr " + src + ", ptr " + slices[0] + ", ptr " + end + ")");
            line(val(out) + " = extractvalue {i32,ptr,i32} " + tuple + ", 0");
            return line("br label %" + block(b->succs[1]));
        }
        // IA-32 can replace only the low byte of a zeroed register.
        String body = "xorl $2, $2; xorl $1, $1; 1: ";
        for (int h = 0; h < 2; ++h) {
            body += h ? "xorl 4($4,$1), $0; " : "xorl ($4,$1), $0; ";
            for (int j = 0; j < 4; ++j)
                body += "movb ${0:b}, ${2:b}; shrl $$8, $0; xorl ($5,$2,4), $0; ";
        }
        body += "addl $$8, $1; cmpl $6, $1; jb 1b";
        line(tuple + " = call {i32,i32,i32} asm sideeffect \"" + body +
             "\", \"=&q,=&r,=&q,0,r,r,r,~{memory},~{flags}\"(i32 " + val(acc->ops[0]) +
             ", ptr " + src + ", ptr " + slices[0] + ", i32 " + val(bound) + ")");
        line(val(out) + " = extractvalue {i32,i32,i32} " + tuple + ", 0");
        line(val(idx->ops[1]) + " = extractvalue {i32,i32,i32} " + tuple + ", 1");
        line("br label %" + block(b->succs[1]));
    }

    // Avoid calculating bounds for immediate mismatches. The first
    // comparison is unconditional at entry to the recognized subgraph.
    void bounded_scan(const MCU::ByteScan &s) {
        auto compare = [&](String index) {
            auto load = [&](Inst *base) {
                String address = temp(), ptr = temp(), byte = temp();
                line(address + " = inttoptr i64 " + val(base) + " to ptr");
                line(ptr + " = getelementptr i8, ptr " + address + ", i32 " + index);
                line(byte + " = load i8, ptr " + ptr + ", align 1");
                return byte;
            };
            String a = load(s.left), b = load(s.right), eq = temp();
            line(eq + " = icmp eq i8 " + a + ", " + b);
            return eq;
        };
        Block *early = MCU::short_prefix(s);
        String skip = early ? block(early) : "scan_exit";
        String same = compare("0");
        line("br i1 " + same + ", label %scan_bounds, label %" + skip);
        std::puts("scan_bounds:");
        String first = temp(), rem = temp(), limit = temp(), fits = temp(), more = temp();
        String cap = std::to_string(s.cap->imm - 1);
        line(first + " = add i32 " + val(s.start) + ", 1");
        line(more + " = icmp ult i32 " + first + ", " + val(s.end));
        line(rem + " = sub i32 " + val(s.end) + ", " + first);
        line(fits + " = icmp ult i32 " + rem + ", " + cap);
        line(limit + " = select i1 " + fits + ", i32 " + rem + ", i32 " + cap);
        line("br i1 " + more + ", label %scan_pair, label %" + skip);
        std::puts("scan_pair:");
        String incoming = early ? "" : "[0, %" + block(s.head) + "], [1, %scan_bounds], ";
        if (lx()) return xt_scan_pairs(s, limit, true, incoming);
        if (rv_tuned()) {
            // Compare up to four lanes without speculative loads. Only
            // the matching prefix advances the two pointers. The mismatch
            // labels add 1..4 including the peeled byte, then subtraction
            // recovers the length even across an ILP32 address wrap.
            String a = temp(), b = temp(), tuple = temp(), end = temp(), n = temp();
            line(a + " = trunc i64 " + val(s.left) + " to i32");
            line(b + " = trunc i64 " + val(s.right) + " to i32");
            String body = "li $3, 4; bltu $2, $3, 2f; 1: ";
            for (int j = 1; j <= 4; ++j) {
                String off = std::to_string(j);
                body += "lbu $3, " + off + "($0); lbu $4, " + off + "($1); bne $3, $4, "
                    + std::to_string(9 - j) + "f; ";
            }
            body += "addi $0, $0, 4; addi $1, $1, 4; addi $2, $2, -4; li $3, 4; "
                    "bgeu $2, $3, 1b; beqz $2, 8f; 2: lbu $3, 1($0); lbu $4, 1($1); "
                    "bne $3, $4, 8f; addi $0, $0, 1; addi $1, $1, 1; addi $2, $2, -1; "
                    "bnez $2, 2b; j 8f; 5: addi $0, $0, 1; 6: addi $0, $0, 1; "
                    "7: addi $0, $0, 1; 8: addi $0, $0, 1";
            String type = "{i32,i32,i32,i32,i32}";
            line(tuple + " = call " + type + " asm sideeffect \"" + body +
                 "\", \"=&r,=&r,=&r,=&r,=&r,0,1,2,~{memory}\"(i32 " + a + ", i32 " + b + ", i32 " + limit + ")");
            line(end + " = extractvalue " + type + " " + tuple + ", 0");
            line(n + " = sub i32 " + end + ", " + a);
            line("br label %scan_exit");
            std::puts("scan_exit:");
            line(val(s.result) + " = phi i32 " + incoming + "[" + n + ", %scan_pair]");
            return line("br label %" + block(s.join));
        }
        if (x86_tuned()) return scan_rest(s, limit, incoming);
        String k = temp(), inc = temp(), again = temp();
        line(k + " = phi i32 [1, %scan_bounds], [" + inc + ", %scan_next]");
        same = compare(k);
        line("br i1 " + same + ", label %scan_next, label %scan_exit");
        std::puts("scan_next:");
        line(inc + " = add i32 " + k + ", 1");
        line(again + " = icmp ule i32 " + inc + ", " + limit);
        line("br i1 " + again + ", label %scan_pair, label %scan_exit");
        std::puts("scan_exit:");
        line(val(s.result) + " = phi i32 " + incoming + "[" + k + ", %scan_pair], [" + inc + ", %scan_next]");
        line("br label %" + block(s.join));
    }

    void byte_scan(const MCU::ByteScan &s) {
        // The first comparison is unconditional. After i+1 wraps, use
        // the wrapped value exactly as in the original unsigned test.
        // count = 1 + min(cap-1, end - min(end, i+1)).
        String first = temp(), lo = temp(), rem = temp(), take = temp(), count = temp();
        line(first + " = add i32 " + val(s.start) + ", 1");
        line(lo + " = call i32 asm \"minu $0, $1, $2\", \"=a,a,a\"(i32 " + first + ", i32 " + val(s.end) + ")");
        line(rem + " = sub i32 " + val(s.end) + ", " + lo);
        line(take + " = call i32 asm \"minu $0, $1, $2\", \"=a,a,a\"(i32 " + rem +
             ", i32 " + std::to_string(s.cap->imm - 1) + ")");
        line(count + " = add i32 " + take + ", 1");
        xt_scan_pairs(s, count, false, "");
    }

    void xt_scan_pairs(const MCU::ByteScan &s, const String &count, bool peeled, const String &incoming) {
        String off = peeled ? "1" : "0";
        String a = temp(), b = temp(), scan = temp(), end = temp();
        line(a + " = trunc i64 " + val(s.left) + " to i32");
        line(b + " = trunc i64 " + val(s.right) + " to i32");
        // Jump over arbitrary alignment fill. MOV.N + LOOP places the
        // first three-byte load at offset 1 in a four-byte fetch word.
        // A taken branch to LEND exits without updating the right cursor.
        String tuple = "{i32,i32,i32,i32}";
        line(scan + " = call " + tuple + " asm sideeffect \"j 1f\\0A.p2align 2\\0A1: mov.n $0, $4"
             "\\0Aloop $6, 2f\\0Al8ui $2, $0, " + off + "\\0Al8ui $3, $1, " + off + "\\0Aaddi.n $0, $0, 1"
             "\\0Abne $2, $3, 2f\\0Aaddi.n $1, $1, 1\\0A2:\", "
             "\"=&a,=&a,=&a,=&a,a,1,a,~{memory}\"(i32 " + a + ", i32 " + b + ", i32 " + count + ")");
        line(end + " = extractvalue " + tuple + " " + scan + ", 1");
        if (peeled) {
            String matched = temp(), length = temp();
            line(matched + " = sub i32 " + end + ", " + b);
            line(length + " = add i32 " + matched + ", 1");
            line("br label %scan_exit");
            std::puts("scan_exit:");
            line(val(s.result) + " = phi i32 " + incoming + "[" + length + ", %scan_pair]");
            return line("br label %" + block(s.join));
        }
        line(val(s.result) + " = sub i32 " + end + ", " + b);
        line("br label %" + block(s.join));
    }

    void lookup(String dst, String tab, String t, String index) {
        String p = temp(), x = temp();
        line(p + " = getelementptr " + t + ", ptr " + tab + ", i32 " + index);
        line(x + " = load " + t + ", ptr " + p + (mcu() && t == "i16" ? ", align 2" : ", align 1"));
        line(dst + " = zext " + t + " " + x + " to i32");
    }
    unsigned reverse_width(Inst *i) {
        // Only the top bits of RBIT are needed by an extraction. Emit
        // the minimum number of byte table accesses for all consumers.
        unsigned low = 32;
        for (Inst *u : insts_of(f))
            for (Inst *v : u->ops)
                if (v == i) {
                    if (u->op != Op::Shr || u->ops[0] != i || !u->ops[1]->is_const()) low = 0;
                    else low = std::min(low, u32(u->ops[1]->imm));
                }
        return low >= 16 && low < 32 ? (low >= 24 ? 8 : 16) : 32;
    }
    void reverse(Inst *i) {
        String x = val(i->ops[0]), result;
        if (rbit()) return line(val(i) + " = call i32 @llvm.bitreverse.i32(i32 " + x + ")");
        unsigned bits = reverse_width(i);
        // Keep the reversed byte low. Adjust every extraction
        // below, avoiding a left shift followed by its inverse.
        if ((thumb_tuned() || x86_tuned() || rv_tuned() || lx()) && bits == 8) {
            String idx = temp();
            u32 hi;
            if (MCU::byte_page(i->ops[0], hi))
                line(idx + " = sub i32 " + x + ", " + std::to_string(hi << 8));
            else line(idx + " = and i32 " + x + ", 255");
            if (rv_tuned() && !i->block->loop_depth) {
                // In straight-line code materialize only the high address.
                // Keep the low relocation on the indexed byte load. When a
                // bound proves a single page, absorb a small positive bias.
                String address = "$2";
                Inst *arg = i->ops[0];
                if (MCU::byte_page(arg, hi)) {
                    u32 bias = u32(arg->ops[1]->imm) & 255;
                    if (bias) address += "+" + std::to_string(bias);
                    idx = val(arg->ops[0]);
                }
                return line(val(i) + " = call i32 asm \".option push; .option norelax; "
                     "lui $0, %hi(" + address + "); add $0, $0, $1; lbu $0, %lo(" + address + ")($0); .option pop\", "
                     "\"=&r,r,i,~{memory}\"(i32 " + idx + ", ptr @.rev)");
            }
            return lookup(val(i), "@.rev", "i8", idx);
        }
        u32 page;
        if (level >= 12 && bits == 8 && MCU::byte_page(i->ops[0], page)) {
            String idx = temp(), elt = temp();
            line(idx + " = sub i32 " + x + ", " + std::to_string(page << 8));
            lookup(elt, "@.rev", "i8", idx);
            return line(val(i) + " = shl i32 " + elt + ", 24");
        }
        for (unsigned k = 0; k < bits; k += 8) {
            String idx = temp(), elt = temp(), shifted = temp(), part = temp();
            line(shifted + " = lshr i32 " + x + ", " + std::to_string(k));
            line(idx + " = and i32 " + shifted + ", 255");
            lookup(elt, "@.rev", "i8", idx);
            line(part + " = shl i32 " + elt + ", " + std::to_string(24 - k));
            if (!k) result = part;
            else {
                String prev = result;
                result = temp();
                line(result + " = or i32 " + prev + ", " + part);
            }
        }
        line(val(i) + " = or i32 " + result + ", 0");
    }
    // When the loaded byte only contributes to a masked XOR, put it
    // directly in the memory source of XORB. Do not move it across writes.
    bool byte_mix(Inst *i) {
        if (level < 7 || i->ty != Ty::I32 || !BitWindow::right(i, Op::And, 255)) return false;
        Inst *mix = i->ops[0];
        if (mix->op != Op::Xor || mix->block != i->block) return false;
        Inst *src = mix->ops[1];
        if (src->op != Op::Load || src->mem != Ty::I8 || src->block != i->block || src->ty != Ty::I32) return false;
        if (uses[src->id] != 1 || uses[mix->id] != 1) return false;
        Block *b = i->block;
        for (usize k = b->index_of(src) + 1; k < b->index_of(i); ++k)
            if (!is_pure(b->insts[k]->op)) return false;
        String p = temp();
        line(p + " = inttoptr i64 " + val(src->ops[0]) + " to ptr");
        String move = level >= 9 && cpu != "i386" ? "xorl $0, $0; movb ${1:b}, ${0:b}" : "movzbl ${1:b}, $0";
        line(val(i) + " = call i32 asm \"" + move +
             "; xorb $2, ${0:b}\", "
             "\"=&q,q,*m,~{flags}\"(i32 " +
             val(mix->ops[0]) + ", ptr elementtype(i8) " + p + ")");
        return true;
    }
    // Only the proven reflected recurrence reaches this selector. Keep
    // slice zero identical to the data copied into the caller's table.
    String slices[4];
    unsigned slice_count() const {
        if (level == 13) return 2;
        return x86() || level == 14 || level == 16 || rv_compact() || lx_compact() ? 1 : 4;
    }
    void prepare_slices(Block *init, Inst *base, Vec<u32> rows, String &tab) {
        // Exhaustively prove GF(2) linearity instead of relying on the
        // syntax of the initializer after reassociation and unrolling.
        if (rows.size() != 256 || rows[0] != 0) return;
        for (u32 j = 1; j < 256; ++j) {
            u32 bit = j & (0u - j);
            if (rows[j] != (rows[bit] ^ rows[j ^ bit])) return;
        }
        usize before = f.blocks.size();
        IeeeCrc::bulk(f, init, base, x86() ? 1 : 4, x86());
        if (before == f.blocks.size()) return;
        if (lx() || ((x86_tuned() || rv_compact()) && slice_count() == 1)) wide_crc = f.blocks[before];
        eliminate_dead_code(f);
        compute_rpo(f);
        if (verify_enabled()) {
            compute_dominators(f);
            verify(f);
            verify_dominance(f, "mcu_crc");
        }
        if (level >= 12) {
            // Recover T[i] as T[i & 15] XOR T[i & 240]. The original
            // destination already provides all 256 writable words.
            // Tuned IA-32, RV32 and LX can use just eight basis words.
            Vec<u32> small;
            if (x86_tuned() || rv_tuned() || lx()) {
                for (u32 j = 1; j < 256; j <<= 1) small.push_back(rows[j]);
            } else {
                for (u32 j = 0; j < 16; ++j) small.push_back(rows[j]);
                for (u32 j = 0; j < 16; ++j) small.push_back(rows[j << 4]);
            }
            tab = pooled(init_pool, small, tab);
            slices[0] = temp();
        }
        const Vec<u32> first = rows;
        for (unsigned j = 1; j < slice_count(); ++j) {
            for (u32 &v : rows) v = first[v & 255] ^ (v >> 8);
            slices[j] = pooled(init_pool, rows, "@.slice." + f.name + "." + std::to_string(j));
        }
    }

    // Keep three table results in flight before the first reduction.
    // Recycle the second temporary for the fourth load, leaving an
    // independent XOR between that load and its use.
    String xt_crc_word(const String &mix) {
        String tuple = "{i32,i32,i32}", values = temp(), result = temp();
        line(values + " = call " + tuple + " asm sideeffect \""
             "extui $0, $3, 0, 8\\0Aaddx4 $0, $0, $4\\0Al32i.n $0, $0, 0\\0A"
             "extui $1, $3, 8, 8\\0Aaddx4 $1, $1, $5\\0Al32i.n $1, $1, 0\\0A"
             "extui $2, $3, 16, 8\\0Aaddx4 $2, $2, $6\\0Al32i.n $2, $2, 0\\0A"
             "xor $0, $0, $1\\0Aextui $1, $3, 24, 8\\0Aaddx4 $1, $1, $7\\0A"
             "l32i.n $1, $1, 0\\0Axor $0, $0, $2\\0Axor $0, $0, $1\", "
             "\"=&a,=&a,=&a,a,a,a,a,a,~{memory}\"(i32 " + mix + ", ptr " + slices[3] +
             ", ptr " + slices[2] + ", ptr " + slices[1] + ", ptr " + slices[0] + ")");
        line(result + " = extractvalue " + tuple + " " + values + ", 0");
        return result;
    }

    // Process a word in groups of 1, 2, or 4 bytes, XORing the partial
    // table contributions with any unconsumed high bits.
    // The byte tail uses the same first slice and never reads past the input.
    void software_crc(Inst *i) {
        if (slices[0].empty()) fatal("missing MCU CRC proof");
        String state = val(i->ops[0]), input = val(i->ops[1]);
        bool wide = i->ops[1]->ty == Ty::I64;
        for (unsigned half = 0; half < (wide ? 2u : 1u); ++half) {
            String word = input;
            if (wide) {
                if (half) {
                    word = temp();
                    line(word + " = lshr i64 " + input + ", 32");
                }
                String lo = temp();
                line(lo + " = trunc i64 " + word + " to i32");
                word = lo;
            }
            String mix = temp(), result;
            line(mix + " = xor i32 " + state + ", " + word);
            unsigned width = wide ? slice_count() : 1;
            if (xt_tuned() && width == 4) {
                state = xt_crc_word(mix);
                continue;
            }
            for (unsigned group = 0; group < (wide ? 4u : 1u); group += width) {
                result.clear();
                if (width < 4) {
                    result = temp();
                    if (xt_tuned() && width == 2) extract(result, mix, 16, 16);
                    else line(result + " = lshr i32 " + (wide ? mix : state) + ", " + std::to_string(width * 8));
                }
                for (unsigned k = 0; k < width; ++k) {
                    String shifted = temp(), index = temp(), ptr = temp(), elt = temp();
                    if (xt_tuned()) extract(index, mix, 8 * k, 8);
                    else {
                        line(shifted + " = lshr i32 " + mix + ", " + std::to_string(8 * k));
                        line(index + " = and i32 " + shifted + ", 255");
                    }
                    line(ptr + " = getelementptr i32, ptr " + slices[width - 1 - k] + ", i32 " + index);
                    line(elt + " = load i32, ptr " + ptr + (x86() ? ", align 1" : ", align 4"));
                    if (result.empty()) result = elt;
                    else {
                        String sum = temp();
                        line(sum + " = xor i32 " + result + ", " + elt);
                        result = sum;
                    }
                }
                mix = result;
            }
            state = result;
        }
        line(val(i) + " = or i32 " + state + ", 0");
    }

    void instruction(Inst *i, Block *b) {
        if (i->op == Op::Const || (!mcu() && byte_mix(i))) return;
        String t = ty(i->ty), d = val(i) + " = ";
        String x, y, s;
        if (!i->ops.empty()) x = val(i->ops[0]), s = ty(i->ops[0]->ty);
        if (i->ops.size() > 1) y = val(i->ops[1]);
        auto binary = [&](String op) {
            if (i->ops[1]->ty != i->ty) {
                if (i->ty != Ty::I64 || i->ops[1]->ty != Ty::I32) fatal("ia32: mixed widths");
                String z = temp();
                line(z + " = zext i32 " + y + " to i64");
                y = z;
            }
            line(d + op + " " + t + " " + x + ", " + y);
        };
        auto compare = [&](String op) {
            String cc = temp();
            auto byte = [](Inst *v) {
                return v->op == Op::Load && v->mem == Ty::I8 && !v->mem_signed && v->ty == Ty::I32;
            };
            if (!mcu() && level >= 8 && (op == "ne" || op == "eq") && byte(i->ops[0]) && byte(i->ops[1])) {
                String a = temp(), b8 = temp();
                line(a + " = trunc i32 " + x + " to i8");
                line(b8 + " = trunc i32 " + y + " to i8");
                line(cc + " = icmp " + op + " i8 " + a + ", " + b8);
            } else line(cc + " = icmp " + op + " " + s + " " + x + ", " + y);
            line(d + "zext i1 " + cc + " to " + t);
        };
        switch (i->op) {
        case Op::Arg:
            if (i->ty == Ty::I64) line(d + "zext i32 %a" + std::to_string(i->imm) + " to i64");
            return;
        case Op::Add:
            return binary("add");
        case Op::Sub:
            return binary("sub");
        case Op::Mul: {
            // For 2^k - (1+2^s), avoid the slow early-x86 multiplier.
            // Keep LEA separate so the selector cannot reassociate it.
            if (!mcu() && level >= 6 && t == "i32" && i->ops[1]->is_const()) {
                u32 m = u32(i->ops[1]->imm);
                if (m > 8 && m < 65536) {
                    u32 bit = std::bit_width(m), scale = (1u << bit) - m - 1;
                    if (scale == 2 || scale == 4 || scale == 8) {
                        String a = temp(), h = temp();
                        line(a + " = call i32 asm \"leal ($1,$1," + std::to_string(scale) + "), $0\", \"=r,r\"(i32 " +
                             x + ")");
                        line(h + " = shl i32 " + x + ", " + std::to_string(bit));
                        return line(d + "sub i32 " + h + ", " + a);
                    }
                }
            }
            if (cpu == "rv32imc" && level >= 12 && t == "i32" && i->ops[1]->is_const() && b->loop_depth > 0) {
                u32 k = u32(i->ops[1]->imm);
                // RV32M can replace two shifts and an add with one MUL.
                // Keep the materialized constant small enough for a single LI.
                bool shifted_pair = rv_fast() && !(k & 1) && std::popcount(k) == 2;
                if (k <= 2047 && (shifted_pair || (k >= 7 && !(k & (k + 1)))))
                    return line(d + "call i32 asm \"mul $0, $1, $2\", \"=r,r,r\"(i32 " + x + ", i32 " + y + ")");
            }
            return binary("mul");
        }
        case Op::Xor:
            return binary("xor");
        case Op::Or:
            return binary("or");
        case Op::And:
            // Avoid materializing and spilling a loop-invariant mask on
            // Xtensa. EXTUI encodes widths 1..16 in the instruction.
            if (level >= 8 && (cpu == "esp32" || cpu == "esp32s3") &&
                t == "i32" && i->ops[1]->is_const()) {
                u32 mask = u32(i->ops[1]->imm);
                Inst *src = i->ops[0];
                u32 page;
                if (xt_tuned() && BitWindow::right(src, Op::Shr, 8) &&
                    MCU::byte_page(src->ops[0], page))
                    return line(d + "add i32 0, " + std::to_string(page & mask));
                if (mask && mask <= 65535 && !(mask & (mask + 1))) {
                    line(d + "call i32 asm \"extui $0, $1, 0, " + std::to_string(std::bit_width(mask)) +
                         "\", \"=a,a\"(i32 " + x + ")");
                    return;
                }
            }
            return binary("and");
        case Op::Shl:
            return binary("shl");
        case Op::Shr: {
            if (prefix_width && i->ops[0]->op == Op::GOp && i->ops[0]->imm == i64(GOpKind::SelectTable) &&
                i->ops[1]->is_const(12)) return line(d + "or i32 %prefix_width, 0");
            if (((cpu == "m0" && thumb_tuned()) || x86_tuned() || rv_tuned() || lx()) && i->ops[0]->op == Op::GOp &&
                i->ops[0]->imm == i64(GOpKind::BitReverse) && reverse_width(i->ops[0]) == 8)
                return line(d + "lshr i32 " + x + ", " + std::to_string(i->ops[1]->imm - 24));
            u32 page;
            if (level >= 12 && i->ops[1]->is_const(8) && MCU::byte_page(i->ops[0], page))
                return line(d + "add i32 0, " + std::to_string(page));
            // (byte << 8) >> n has no discarded high bits when the byte
            // was itself produced by an unsigned right shift of 24.
            Inst *src = i->ops[0];
            if ((xt_tuned() || thumb_tuned() || x86_tuned() || rv_tuned()) && t == "i32" && BitWindow::right(src, Op::Shl, 8) &&
                BitWindow::right(src->ops[0], Op::Shr, 24) && i->ops[1]->is_const() &&
                u32(i->ops[1]->imm) < 8)
                return line(d + "shl i32 " + val(src->ops[0]) + ", " + std::to_string(8 - i->ops[1]->imm));
            return binary("lshr");
        }
        case Op::Sar:
            return binary("ashr");
        case Op::Eq:
            return compare("eq");
        case Op::Ne:
            return compare("ne");
        case Op::Ult:
            return compare("ult");
        case Op::Ule:
            return compare("ule");
        case Op::Ugt: {
            // Sink a constant addition into the comparison when an
            // unsigned mask proves the sum cannot wrap.
            Inst *src = i->ops[0];
            if ((xt_tuned() || thumb_tuned() || x86_tuned() || rv_tuned()) && s == "i32" && src->op == Op::Add && src->ops[1]->is_const() &&
                i->ops[1]->is_const() && src->ops[0]->op == Op::And && src->ops[0]->ops[1]->is_const()) {
                u32 add = u32(src->ops[1]->imm), limit = u32(i->ops[1]->imm);
                if (add <= limit && u32(src->ops[0]->ops[1]->imm) <= ~add) {
                    x = val(src->ops[0]);
                    y = std::to_string(limit - add);
                }
            }
            return compare("ugt");
        }
        case Op::Uge:
            return compare("uge");
        case Op::Slt:
            return compare("slt");
        case Op::Sle:
            return compare("sle");
        case Op::Sgt:
            return compare("sgt");
        case Op::Sge:
            return compare("sge");
        case Op::Not:
            return line(d + "xor " + t + " " + x + ", -1");
        case Op::Neg:
            return line(d + "sub " + t + " 0, " + x);
        case Op::ZExt:
            return line(d + "zext " + s + " " + x + " to " + t);
        case Op::SExt:
            return line(d + "sext " + s + " " + x + " to " + t);
        case Op::Trunc:
            return line(d + "trunc " + s + " " + x + " to " + t);
        case Op::Load:
        case Op::Store: {
            String p = temp(), mt = ty(i->mem);
            line(p + " = inttoptr " + s + " " + x + " to ptr");
            if (!mcu() && i->op == Op::Store && contains(fused, i)) {
                // This is the exact read/modify/write built by byte_or.
                // Constrain the source to AL/BL/CL/DL on pre-REX x86.
                line("call void asm sideeffect \"orb ${0:b}, ($1)\", \"q,r,~{memory},~{flags}\"(i32 " +
                     val(i->ops[1]->ops[1]) + ", ptr " + p + ")");
                return;
            }
            String address = ", ptr " + p + ", align " + std::to_string(mcu() ? i->align() : 1);
            if (i->op == Op::Store) {
                if (i->ops[1]->ty != i->mem && !i->ops[1]->is_const()) {
                    String a = temp();
                    line(a + " = trunc " + ty(i->ops[1]->ty) + " " + y + " to " + mt);
                    y = a;
                }
                return line("store " + mt + " " + y + address);
            }
            // These two Xtensa configurations support unaligned data RAM
            // reads. L16UI already zero-extends its halfword. Keep a memory
            // operand for ordering with potentially aliasing stores.
            if (level >= 7 && (cpu == "esp32" || cpu == "esp32s3") &&
                i->align() == 1 && mt == "i16" && !i->mem_signed && t == "i32") {
                line(d + "call i32 asm \"l16ui $0, $1, 0\", \"=a,a,*m\"(ptr " + p +
                     ", ptr elementtype(i16) " + p + ")");
                return;
            }
            if (cpu.empty() && level == 10 && mt == "i8" && !i->mem_signed && t == "i32") {
                line(d +
                     "call i32 asm \"xorl $0, $0; movb $1, ${0:b}\", "
                     "\"=&q,*m,~{flags}\"(ptr elementtype(i8) " +
                     p + ")");
                return;
            }
            if (mt == t) return line(d + "load " + mt + address);
            String a = temp();
            line(a + " = load " + mt + address);
            return line(d + (i->mem_signed ? "sext " : "zext ") + mt + " " + a + " to " + t);
        }
        case Op::Phi: {
            String out = d + "phi " + t + " ";
            for (usize k = 0; k < i->ops.size(); ++k)
                out += (k ? ", [ " : "[ ") + val(i->ops[k]) + ", %" + block(b->preds[k]) + " ]";
            if (b == copy.exit) {
                Inst *v = i->ops[copy.edge];
                out += ", [ " + (v == copy.advance ? String("%copy_end") : val(v)) + ", %copy_fast ]";
            }
            return line(out);
        }
        case Op::Call: {
            if (!i->callee || !exported(i->callee) || i->ops.size() != i->callee->params.size())
                fatal("ia32: unsupported call in {}", f.name);
            String out = (i->ty == Ty::None ? String() : d) + "call " + t + (reg_args(i->callee) ? " @.reg." : " @") + i->callee->name + "(";
            for (usize k = 0; k < i->ops.size(); ++k) {
                Inst *a = i->ops[k];
                String arg = val(a);
                if (a->ty == Ty::I64) {
                    arg = temp();
                    line(arg + " = trunc i64 " + val(a) + " to i32");
                }
                out += (k ? ", i32 " : "i32 ") + (reg_args(i->callee) ? String("inreg ") : String()) + arg;
            }
            return line(out + ")");
        }
        case Op::Select:
        case Op::CondBr: {
            String cc = temp();
            line(cc + " = icmp ne " + s + " " + x + ", 0");
            if (i->op == Op::Select)
                return line(d + "select i1 " + cc + ", " + t + " " + y + ", " + t + " " + val(i->ops[2]));
            return line("br i1 " + cc + ", label %" + block(b->succs[0]) + ", label %" + block(b->succs[1]));
        }
        case Op::Br:
            if (b == copy.pre) return forward_copy(b);
            return line("br label %" + block(b->succs[0]));
        case Op::Ret:
            return line(i->ops.empty() ? "ret void" : "ret " + s + " " + x);
        case Op::GOp:
            if (!cpu.empty() && i->imm == i64(GOpKind::IeeeCrc)) return software_crc(i);
            if (i->imm == i64(GOpKind::BitReverse)) return reverse(i);
            if (i->imm == i64(GOpKind::SelectTable)) return pair_lookup(val(i), x, i->ops[0]);
            break;
        default:
            break;
        }
        fatal("ia32: unsupported {} in {}", op_name(i->op), f.name);
    }

    // T[0]=0. Given the first N entries, reconstruct T[N..2*N)
    // from the preceding N words and the single basis word T[N].
    // The negative byte stride always points to initialized storage.
    void basis_rows(Block *b, Inst *dest, const String &tab) {
        line(slices[0] + " = inttoptr i64 " + val(dest) + " to ptr");
        line(temp() + " = call {ptr,ptr,i32,i32,i32,i32} asm sideeffect \""
             "movl $$0, ($0); addl $$4, $0; movl $$-4, $2; "
             "1: movl ($1), $3; movl $2, $4; "
             "2: movl ($0,$2), $5; xorl $3, $5; movl $5, ($0); "
             "addl $$4, $0; addl $$4, $4; jnz 2b; "
             "addl $$4, $1; addl $2, $2; cmpl $$-1024, $2; jne 1b\", "
             "\"=&r,=&r,=&r,=&r,=&r,=&r,0,1,~{flags},~{memory}\"(ptr " + slices[0] + ", ptr " + tab + ")");
        line("br label %" + block(b->succs[1]));
    }

    // Low half of tab contains 16 low-nibble words. The upper half
    // starts at byte 64. Use each of its words for one full row.
    // Matched LDM/STM lists preserve order. Both pointers write back,
    // with only the source rewound. All operands fit Thumb-1 low regs.
    void thumb_rows(Block *b, Inst *dest, const String &tab) {
        line(slices[0] + " = inttoptr i64 " + val(dest) + " to ptr");
        String body = "movs $2, #64\\0A1: ldr $3, [$1, $2]\\0A";
        for (int j = 0; j < 4; ++j) {
            body += "ldmia $1!, {r0,r1,r2,r3}\\0A";
            for (int k = 0; k < 4; ++k)
                body += "eors r" + std::to_string(k) + ", $3\\0A";
            body += "stmia $0!, {r0,r1,r2,r3}\\0A";
        }
        body += "subs $1, #64\\0Aadds $2, #4\\0Acmp $2, #128\\0Ablo 1b";
        line(temp() + " = call {ptr,ptr,i32,i32} asm sideeffect \"" + body +
             "\", \"=&l,=&l,=&l,=&l,0,1,~{r0},~{r1},~{r2},~{r3},~{cc},~{memory}\"(ptr " +
             slices[0] + ", ptr " + tab + ")");
        line("br label %" + block(b->succs[1]));
    }

    // RV32IMC has a zero register and no multiple-store instruction.
    // Keep an end pointer and use constant offsets from a single cursor.
    void rv_clear(Block *b, Inst *base, unsigned trips) {
        String p = temp(), end = temp();
        line(p + " = trunc i64 " + val(base) + " to i32");
        line(end + " = add i32 " + p + ", " + std::to_string(16 * trips));
        // x0 cannot be the data operand of C.SW. Fit 24 compressed
        // stores and the partial-entry setup in the old 64-byte budget.
        // On the first trip skip directly to the stores for the remainder.
        bool dense = !rv_compact() && trips >= 16;
        unsigned batch = dense ? 6 : (!rv_compact() && trips % 4 == 0 ? 4 : 1);
        unsigned skip = (batch - trips % batch) % batch;
        String body = dense ? "li a5, 0; " : "";
        if (skip) body += "addi $0, $0, -" + std::to_string(16 * skip) + "; j 2f; ";
        body += "1: ";
        for (unsigned j = 0; j < 4 * batch; ++j) {
            if (skip && j == 4 * skip) body += "2: ";
            body += String(dense ? "sw a5, " : "sw zero, ") + std::to_string(4 * j) + "($0); ";
        }
        body += "addi $0, $0, " + std::to_string(16 * batch) + "; bne $0, $2, 1b";
        String constraints = dense ? "=&{a4},0,r,~{a5},~{memory}" : "=&r,0,r,~{memory}";
        line(temp() + " = call i32 asm sideeffect \"" + body + "\", \"" + constraints + "\"(i32 " + p +
             ", i32 " + end + ")");
        line("br label %" + block(b->succs[1]));
    }

    void word_loop(const WordLoops::Plan &p) {
        auto ptr = [&](Inst *v) {
            String narrow = temp();
            line(narrow + " = trunc i64 " + val(v) + " to i32");
            return narrow;
        };
        String x = ptr(p.src), y = ptr(p.dst), n = val(p.c.bound);
        if (lx_fast() && p.taps) {
            String w = ptr(p.weights);
            line(temp() + " = call {i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32} asm sideeffect \"" +
                 MCU::xt_window(p) + "\", \"=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,0,1,2,3,~{memory}\""
                 "(i32 " + x + ", i32 " + y + ", i32 " + n + ", i32 " + w + ")");
        } else if (lx_fast()) {
            line(temp() + " = call {i32,i32,i32,i32,i32,i32,i32,i32} asm sideeffect \"" + MCU::xt_bytes() +
                 "\", \"=&a,=&a,=&a,=&a,=&a,=&a,=&a,=&a,0,1,a,~{memory}\""
                 "(i32 " + x + ", i32 " + n + ", i32 " + y + ")");
        } else if (p.taps) {
            String w = ptr(p.weights);
            line(temp() + " = call {i32,i32,i32} asm sideeffect \"" + MCU::rv_window(p) +
                 "\", \"=&r,=&r,=&r,0,1,2,r,~{a3},~{a4},~{a5},~{a6},~{a7},~{t0},~{t1},~{t2},~{t3},~{t4},~{s1},~{t6},~{memory}\""
                 "(i32 " + x + ", i32 " + y + ", i32 " + n + ", i32 " + w + ")");
        } else {
            line(temp() + " = call {i32,i32} asm sideeffect \"" + MCU::rv_bytes() +
                 "\", \"=&r,=&r,0,1,r,~{a3},~{a4},~{a5},~{t0},~{t1},~{t2},~{memory}\""
                 "(i32 " + x + ", i32 " + n + ", i32 " + y + ")");
        }
        line("br label %" + block(p.c.exit));
    }

    void thumb_clear(Block *b, Inst *base, unsigned trips) {
        unsigned batch = trips % 4 == 0 ? 4 : 1;
        String body = "movs r0, #0\\0Amovs r1, #0\\0Amovs r2, #0\\0Amovs r3, #0\\0A1: ";
        for (unsigned j = 0; j < batch; ++j) body += "stmia $0!, {r0,r1,r2,r3}\\0A";
        body += "subs $1, #1\\0Abne 1b";
        String p = temp();
        line(p + " = trunc i64 " + val(base) + " to i32");
        line(temp() + " = call {i32,i32} asm sideeffect \"" + body +
             "\", \"=&l,=&l,0,1,~{r0},~{r1},~{r2},~{r3},~{cc},~{memory}\"(i32 " + p +
             ", i32 " + std::to_string(trips / batch) + ")");
        line("br label %" + block(b->succs[1]));
    }

    // Keep an explicit bounded loop. A memcpy libcall can introduce ABI
    // helpers and variable alignment paths in freestanding programs.
    void copy_words(Block *b, Inst *dest, String tab, usize n) {
        bool compact = level >= 12 && slices[0].starts_with("%");
        if (compact && lx()) {
            // Double the initialized prefix with one more XOR basis
            // contribution each time. The inner loop starts at count one.
            line(slices[0] + " = inttoptr i64 " + val(dest) + " to ptr");
            line(temp() + " = call {ptr,ptr,i32,i32,i32,i32} asm sideeffect \""
                 "movi.n $2, 1\\0Amovi.n $3, 0\\0As32i.n $3, $6, 0\\0Aaddi.n $0, $6, 4\\0A"
                 "j 1f\\0A.p2align 2\\0A1: l32i.n $3, $1, 0\\0Amov.n $4, $6\\0A"
                 "addi.n $1, $1, 4\\0Aloop $2, 2f\\0Al32i.n $5, $4, 0\\0Aaddi.n $4, $4, 4\\0A"
                 "xor $5, $5, $3\\0As32i.n $5, $0, 0\\0Aaddi.n $0, $0, 4\\0A"
                 "2: add.n $2, $2, $2\\0Abnei $2, 256, 1b\", "
                 "\"=&a,=&a,=&a,=&a,=&a,=&a,a,1,~{memory}\"(ptr " + slices[0] + ", ptr " + tab + ")");
            return line("br label %" + block(b->succs[1]));
        }
        if (compact && rv_tuned()) {
            // Grow each proven linear table by doubling the initialized
            // prefix. The next half is the existing half XOR one basis row.
            line(slices[0] + " = inttoptr i64 " + val(dest) + " to ptr");
            String body = "lw $3, 0($1); sw zero, 0($0); sw $3, 4($0); addi $1, $1, 4; "
                          "li $2, 8; addi $0, $0, 8; "
                          "1: lw $3, 0($1); sub $4, $0, $2; add $5, $0, $2; "
                          "2: lw $6, 0($4); addi $4, $4, 8; xor $6, $6, $3; sw $6, 0($0); "
                          "lw $6, -4($4); addi $0, $0, 8; xor $6, $6, $3; sw $6, -4($0); "
                          "bne $0, $5, 2b; addi $1, $1, 4; "
                          "slli $2, $2, 1; li $3, 1024; bne $2, $3, 1b";
            line(temp() + " = call {ptr,ptr,i32,i32,i32,i32,i32} asm sideeffect \"" + body +
                 "\", \"=&r,=&r,=&r,=&r,=&r,=&r,=&r,0,1,~{memory}\"(ptr " + slices[0] + ", ptr " + tab + ")");
            line("br label %" + block(b->succs[1]));
            return;
        }
        if (compact && x86_tuned()) return basis_rows(b, dest, tab);
        if (compact && thumb_tuned()) return thumb_rows(b, dest, tab);
        unsigned step = compact ? 4 : n % 8 == 0 ? 8 : 1;
        String idx = temp(), next = temp(), ptr = compact ? slices[0] : temp(), again = temp();
        line(idx + " = phi i32 [ 0, %" + block(b->preds[0]) + " ], [ " + next + ", %" + block(b) + " ]");
        line(ptr + " = inttoptr i64 " + val(dest) + " to ptr");
        String high, low = idx;
        if (compact) {
            String group = temp(), index = temp(), addr = temp();
            low = temp();
            high = temp();
            if (xt_tuned()) {
                extract(low, idx, 0, 4);
                extract(group, idx, 4, 4);
            } else {
                line(low + " = and i32 " + idx + ", 15");
                line(group + " = lshr i32 " + idx + ", 4");
            }
            line(index + " = add i32 " + group + ", 16");
            line(addr + " = getelementptr i32, ptr " + tab + ", i32 " + index);
            line(high + " = load i32, ptr " + addr + ", align 4");
        }
        for (unsigned j = 0; j < step; ++j) {
            String k = temp(), src = temp(), dst = temp(), v = temp();
            line(k + " = add i32 " + idx + ", " + std::to_string(j));
            String pos = k;
            if (compact) {
                pos = temp();
                line(pos + " = add i32 " + low + ", " + std::to_string(j));
            }
            line(src + " = getelementptr i32, ptr " + tab + ", i32 " + pos);
            line(dst + " = getelementptr i32, ptr " + ptr + ", i32 " + k);
            line(v + " = load i32, ptr " + src + ", align 4");
            if (compact) {
                String value = temp();
                line(value + " = xor i32 " + v + ", " + high);
                v = value;
            }
            line("store i32 " + v + ", ptr " + dst + (x86() ? ", align 1" : ", align 4"));
        }
        line(next + " = add i32 " + idx + ", " + std::to_string(step));
        line(again + " = icmp ult i32 " + next + ", " + std::to_string(n));
        line("br i1 " + again + ", label %" + block(b) + ", label %" + block(b->succs[1]));
    }

    // Terminal packed stores proven by the same recognizer as AArch64.
    // SSL sets SAR to 32-lane. SLL consumes lane and SRL consumes its
    // complement, so no second shift setup or subtraction is needed.
    void xt_field(const Packed64::Field &a, String value, String width, bool shared) {
        String base = temp(), next = temp();
        line(base + " = trunc i64 " + val(a.base) + " to i32");
        String check = shared ? "movi.n $3, 32\\0Asub $1, $3, $1\\0Abgeu $1, $7, 2f"
                              : "addi $1, $1, " + std::to_string(a.width->imm - 33) + "\\0Abltz $1, 2f";
        line(temp() + " = call {i32,i32,i32,i32} asm sideeffect \""
             "srli $0, $5, 5\\0Aaddx4 $0, $0, $4\\0Aextui $1, $5, 0, 5\\0Abeqz $1, 1f\\0A"
             "l32i.n $2, $0, 0\\0Assl $1\\0Asll $3, $6\\0Aor $2, $2, $3\\0As32i.n $2, $0, 0\\0A" +
             check + "\\0Asrl $3, $6\\0As32i.n $3, $0, 4\\0Aj 2f\\0A1: s32i.n $6, $0, 0\\0A2:\", "
             "\"=&a,=&a,=&a,=&a,a,a,a" + (shared ? ",a" : "") + ",~{sar},~{memory}\"(i32 " +
             base + ", i32 " + val(a.pos) + ", i32 " + value + (shared ? ", i32 " + width : "") + ")");
        line(next + " = add i32 " + val(a.pos) + ", " + width);
        line("ret i32 " + next);
    }

    void run() {
        // Merge before the original word-buffer alignment is applied.
        if (rv_tuned() && level == 16) Packed64::merge_fields(f);
        // MCU mode requires naturally aligned original word buffers. Mark
        // these before narrowing so generated byte windows stay align 1.
        if (mcu())
            for (Inst *i : insts_of(f))
                if ((i->op == Op::Load || i->op == Op::Store) && (i->mem == Ty::I32 || i->mem == Ty::I64))
                    i->set_align(4);
        if (level >= 2) {
            bool changed = fold_packed_bytes(f);
            if (fold_bit_reverse(f) || changed) eliminate_dead_code(f);
            BitWindow::lower(f);
        }
        if (!cpu.empty() && level >= 9) MCU::hoist_byte_bases(f);
        if (level >= 5) byte_or(f, fused);
        if (level >= 11) MCU::lower_appends(f, fused, level >= 12, (x86_tuned() || rv_tuned() || lx()) ? &copy : nullptr);
        if (level >= 12) MCU::narrow_counted_loops(f);
        if (rv_fast() || lx_fast()) MCU::forward_selected_words(f);
        if (level >= 3) SelectTable::lower(f, pairs);
        if ((x86_tuned() || rv_tuned() || lx()) && !pairs.empty()) split_ranges(f);
        // Clear only the high bits that the table can actually set.
        // On RV32 a 9-bit mask fits ANDI, whereas 0xfff sign extends.
        if (level >= 11 && !pairs.empty()) {
            u32 mask = 0;
            for (u16 pair : pairs) mask |= pair & 4095;
            for (Inst *i : insts_of(f))
                if (BitWindow::right(i, Op::And, 4095) && i->ops[0]->op == Op::GOp &&
                    i->ops[0]->imm == i64(GOpKind::SelectTable)) {
                    set_operand(i, 1, IRBuilder(f).before(i).constant(Ty::I32, mask));
                    break;
                }
        }

        if (verify_enabled()) {
            compute_rpo(f);
            compute_dominators(f);
            verify(f);
            verify_dominance(f, "ia32");
        }
        if (!pairs.empty()) {
            if (rv_compact() || (lx() && level == 19)) {
                Vec<u16> rows = pairs;
                prefix_bits = MCU::factor_pairs(rows);
                if (prefix_bits) {
                    // The reconstructed value can only share the prefix width
                    // if no suffix addition carries into the high nibble.
                    prefix_width = true;
                    for (usize j = 0; j < pairs.size(); ++j)
                        if ((pairs[j] >> 12) != (rows[j % rows.size()] >> 12)) prefix_width = false;
                    pairs = std::move(rows);
                }
            } else if (level == 16 || (x86() && level == 14)) prefix_bits = MCU::factor_pairs(pairs);
            map = "@.pair." + f.name;
            map = pooled(pair_pool, pairs, map);
        }
        Block *copied = nullptr;
        Inst *dest = nullptr;
        Vec<u32> rows;
        String tab = "@.init." + f.name;
        if (level >= 4)
            for (Block *b : f.blocks) {
                rows.clear();
                if ((dest = initializer(f, b, rows))) {
                    copied = b;
                    break;
                }
            }
        // Preserve the established constant layout for all older profiles.
        if (copied && level < 12) slices[0] = tab = pooled(init_pool, rows, tab);
        if (!cpu.empty() && level >= 6 && copied) prepare_slices(copied, dest, rows, tab);
        if (copied && slices[0].empty()) {
            tab = pooled(init_pool, rows, tab);
            slices[0] = tab;
        }
        if (level >= 12) {
            if (x86()) MCU::fold_offsets(f, -128, 127);
            else if (cpu == "rv32imc") MCU::fold_offsets(f, -2048, 2047);
            else if (cpu == "m0") MCU::fold_offsets(f, 0, 31);
            else if (rbit()) MCU::fold_offsets(f, -255, 4095);
            else MCU::fold_offsets(f, 0, 255);
            compute_rpo(f);
            compute_dominators(f);
            compute_loop_depth(f);
            if (verify_enabled()) {
                verify(f);
                verify_dominance(f, "mcu");
            }
        }
        if (!mcu() && level >= 7) count_operand_uses(f, uses);
        if (f.ret_ty != Ty::I32 && f.ret_ty != Ty::None) fatal("ia32: unsupported result in {}", f.name);
        String sig = "define " + ty(f.ret_ty) + " @" + f.name + "(";
        for (usize k = 0; k < f.params.size(); ++k) {
            if (f.params[k] != Ty::I32 &&
                !(f.params[k] == Ty::I64 && k < f.ia32_ptr_params.size() && f.ia32_ptr_params[k]))
                fatal("ia32: unsupported parameter in {}", f.name);
            sig += (k ? ", i32 %a" : "i32 %a") + std::to_string(k);
        }
        // Preserve the public cdecl ABI. Direct calls within this
        // module pass up to three arguments in registers. A section
        // GC link drops unused public entry stubs.
        if (reg_args(&f)) {
            String args;
            for (usize k = 0; k < f.params.size(); ++k)
                args += (k ? ", i32 inreg %a" : "i32 inreg %a") + std::to_string(k);
            std::puts((sig + ") nounwind {").c_str());
            String target = ty(f.ret_ty) + " @.reg." + f.name + "(" + args;
            line((f.ret_ty == Ty::None ? String() : String("%value = ")) + "call " + target + ")");
            line(f.ret_ty == Ty::None ? "ret void" : "ret i32 %value");
            std::puts("}");
            sig = "define internal " + target;
        }
        String attr;
        // Preserve the full lookup loop schedule in the compact profile.
        bool small_lx = lx_compact() && (level == 19 || pairs.empty());
        if ((((thumb_tuned() || x86_tuned()) && level == 16) || rv_compact() || small_lx) && !copied)
            attr = " minsize optsize";
        else if (x86_tuned()) attr = " optsize";
        if (x86()) attr += " nounwind"; // Freestanding direct calls and integer primitives only.
        std::puts((sig + ")" + attr + " {").c_str());
        MCU::ByteScan scan{};
        bool found = false;
        if (xt_tuned() || thumb_tuned() || x86_tuned() || rv_tuned())
            for (Block *b : f.blocks)
                if (scan.match(f, b)) { found = true; break; }
        Vec<Packed64::Field> fields;
        Vec<Block *> tails;
        if (lx() && !found && !copied && !copy.exit)
            for (Block *b : f.blocks) {
                Packed64::Field a{};
                if (!a.match(b)) continue;
                if (!fields.empty() && (fields[0].base != a.base || fields[0].pos != a.pos)) continue;
                fields.push_back(a);
                Block *put = b->succs[1];
                for (Block *t : {b->succs[0], put, put->succs[0], put->succs[1]}) tails.push_back(t);
            }
        bool shared = level == 19 && fields.size() >= 2;
        for (Block *b : f.blocks) {
            if (std::find(tails.begin(), tails.end(), b) != tails.end()) continue;
            if (found && b != scan.head && scan.removed(b)) continue;
            std::puts((block(b) + ":").c_str());
            if (lx()) {
                bool terminal = false;
                for (auto &a : fields)
                    if (a.head == b) {
                        for (Inst *i : b->insts)
                            if (i != b->terminator()) instruction(i, b);
                        if (shared) line("br label %field_store");
                        else xt_field(a, val(a.value), val(a.width), false);
                        terminal = true;
                        break;
                    }
                if (terminal) continue;
                // In the entered search loop the answer is at least two.
                // Set bit p+1 to implement that clamp before counting zeros.
                unsigned skip;
                if (Inst *src = shift_search(f, b, skip)) {
                    String masked = temp(), zeros = temp();
                    line(masked + " = or i32 " + val(src) + ", " + std::to_string(1u << skip));
                    line(zeros + " = call i32 asm \"nsau $0, $1\", \"=a,a\"(i32 " + masked + ")");
                    line(val(b->insts[0]->ops[1]) + " = sub i32 " + std::to_string(33 - skip) + ", " + zeros);
                    line("br label %" + block(b->succs[1]));
                    continue;
                }
            }
            if (x86_tuned()) {
                unsigned skip;
                if (Inst *src = shift_search(f, b, skip)) {
                    String pair = temp();
                    line(pair + " = call {i32,i32} asm \"shrl $$" + std::to_string(skip) +
                         ", $1; movl $$1, $0; 1: incl $0; shrl $$1, $1; jnz 1b\", "
                         "\"=&r,=&r,1,~{flags}\"(i32 " + val(src) + ")");
                    line(val(b->insts[0]->ops[1]) + " = extractvalue {i32,i32} " + pair + ", 0");
                    line("br label %" + block(b->succs[1]));
                    continue;
                }
            }
            if ((rv_fast() || lx_fast()) && !found && !copied && !copy.exit && b != wide_crc) {
                WordLoops::Plan plan;
                if (plan.match(f, b, WordLoops::Kind::Window) && plan.taps % 4 == 0 && MCU::aligned_words(plan) &&
                    (!lx_fast() || (plan.bias >= -2048 && plan.bias <= 2047))) {
                    word_loop(plan);
                    continue;
                }
                WordLoops::Plan bytes;
                if (bytes.match(f, b, WordLoops::Kind::OrderedBytes) && MCU::aligned_words(bytes)) {
                    word_loop(bytes);
                    continue;
                }
            }
            if (b == wide_crc) {
                crc_loop(b);
                continue;
            }
            if (found && b == scan.head) {
                if (thumb_tuned() || x86_tuned() || rv_tuned() || lx()) bounded_scan(scan);
                else byte_scan(scan);
                continue;
            }
            if ((thumb_tuned() || x86_tuned() || rv_tuned() || lx()) && b != copied) {
                unsigned trips;
                if (Inst *base = MCU::zero_fill(f, b, trips, x86() ? 1 : 4)) {
                    if (x86_tuned()) {
                        String p = temp();
                        line(p + " = inttoptr i64 " + val(base) + " to ptr");
                        line(temp() + " = call {ptr,i32} asm sideeffect \"rep stosl\", "
                             "\"={di},={cx},0,1,{ax},~{memory}\"(ptr " + p + ", i32 " +
                             std::to_string(4 * trips) + ", i32 0)");
                        line("br label %" + block(b->succs[1]));
                    } else if (lx()) {
                        String p = temp();
                        line(p + " = trunc i64 " + val(base) + " to i32");
                        // Trade eight bytes for half the pointer increments on long clears.
                        unsigned batch = lx_fast() && trips >= 32 && trips % 2 == 0 ? 2 : 1;
                        String body = "j 1f\\0A.p2align 2\\0A1: movi.n $1, 0\\0Aloop $3, 2f\\0A";
                        for (unsigned j = 0; j < 4 * batch; ++j)
                            body += "s32i.n $1, $0, " + std::to_string(j * 4) + "\\0A";
                        body += "addi $0, $0, " + std::to_string(16 * batch) + "\\0A2:";
                        line(temp() + " = call {i32,i32} asm sideeffect \"" + body +
                             "\", \"=&a,=&a,0,a,~{memory}\"(i32 " + p + ", i32 " + std::to_string(trips / batch) + ")");
                        line("br label %" + block(b->succs[1]));
                    } else if (rv_tuned()) rv_clear(b, base, trips);
                    else thumb_clear(b, base, trips);
                    continue;
                }
            }
            if (b == copied && (mcu() || (x86() && slices[0].starts_with("%")))) {
                copy_words(b, dest, tab, rows.size());
            } else if (b == copied) {
                String p = temp();
                line(p + " = inttoptr i64 " + val(dest) + " to ptr");
                // Use dwords even when FTLC only retained byte alignment.
                // cdecl requires DF clear. The matching constraints declare
                // all three pointer/count registers modified by the copy.
                line(temp() +
                     " = call {ptr,ptr,i32} asm sideeffect \"rep movsl\", "
                     "\"={di},={si},={cx},0,1,2,~{memory}\"(ptr " +
                     p + ", ptr " + tab + ", i32 " + std::to_string(rows.size()) + ")");
                line("br label %" + block(b->succs[1]));
            } else
                for (Inst *i : b->insts)
                    if (!found || i != scan.result) instruction(i, b);
        }
        if (shared) {
            std::puts("field_store:");
            String values, widths;
            for (auto &a : fields) {
                String from = ", %" + block(a.head) + "]";
                if (!values.empty()) { values += ", "; widths += ", "; }
                values += "[" + val(a.value) + from;
                widths += "[" + val(a.width) + from;
            }
            line("%field_value = phi i32 " + values);
            line("%field_width = phi i32 " + widths);
            xt_field(fields[0], "%field_value", "%field_width", true);
        }
        std::puts("}");
    }
};
void emit(Module &mod, int level, const String &cpu) {
    String triple = (cpu.empty() || cpu == "i386" || cpu == "i486" || cpu == "pentium") ? "i386-unknown-none-elf" :
                    cpu == "m0" ? "thumbv6m-none-eabi" :
                    cpu == "m4" ? "thumbv7em-none-eabi" :
                    cpu.starts_with("m33") ? "thumbv8m.main-none-eabi" :
                    cpu == "rv32imc" ? "riscv32-unknown-elf" : "xtensa-esp-elf";
    std::puts(("target triple = \"" + triple + "\"").c_str());
    if (cpu == "m4" || cpu.starts_with("m33")) std::puts("declare i32 @llvm.bitreverse.i32(i32)");
    if (level >= 2 && cpu != "m4" && !cpu.starts_with("m33")) {
        Vec<u8> rev;
        for (unsigned j = 0; j < 256; ++j) {
            u8 v = 0;
            for (unsigned k = 0; k < 8; ++k)
                v = (v << 1) | ((j >> k) & 1);
            rev.push_back(v);
        }
        data("@.rev", rev);
    }
    Vec<Pair<Vec<u32>, String>> init_pool;
    Vec<Pair<Vec<u16>, String>> pair_pool;
    for (Function *f : mod.funcs)
        if (exported(f)) Writer{*f, level, init_pool, pair_pool, cpu}.run();
}
} // namespace Ftl::Backend::IA32
