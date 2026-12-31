// MIT License, see LICENSE
#pragma once
#include "arch/word_loops.h"
#include "ir/builder.h"

namespace Ftl::Backend::MCU {
using namespace IR;

inline bool aligned_words(const WordLoops::Plan& p) {
    for (Inst* i : p.memory)
        if (i->align() < 4) return false;
    return true;
}

// Read all four lanes before the first store, then update bins in the
// original order. This also handles repeated keys and input/output overlap.
// $0 is the source cursor, $1 the remaining word count and $4 the bin base.
inline String rv_bytes() {
    String body = "2: lbu a3, 0($0); lbu a4, 1($0); lbu t1, 2($0); lbu t0, 3($0); ";
    const String lane[] = {"a3", "a4", "t1", "t0"};
    body += "slli a3, a3, 2; ";
    for (int j = 0; j < 4; ++j) {
        String r = lane[j];
        body += "add " + r + ", " + r + ", $4; lw a5, 0(" + r + "); ";
        if (j < 3)
            body += "slli " + lane[j + 1] + ", " + lane[j + 1] + ", 2; ";
        else
            body += "addi $0, $0, 4; ";
        body += "addi a5, a5, 1; sw a5, 0(" + r + "); ";
    }
    // The original post-tested loop executes once even for a zero bound.
    // Use an end pointer to save a decrement per word. The high two
    // bits of count-1 give the number of additional full address wraps.
    return "bnez $1, 2f; li $1, 1; 2: addi $1, $1, -1; srli t2, $1, 30; "
           "slli $1, $1, 2; add $1, $1, $0; addi $1, $1, 4; " +
           body + "bne $0, $1, 2b; addi t2, t2, -1; bgez t2, 2b";
}

// Tile a sliding dot product over four adjacent outputs. The four live
// samples form a ring: each tap overwrites only the oldest sample and uses
// the same weight for all four accumulators. No data-dependent shortcuts.
// $0, $1, $2 are the input, output and count, $6 is the coefficient base.
inline String rv_window(const WordLoops::Plan& p) {
    auto number = [](int v) { return std::to_string(v); };
    String span = number(4 * p.taps);
    // With n-4 in [0,2^28), every combined span fits in 32 bits.
    // Ranges overlap iff the unsigned distance from a read base to
    // the last output byte is less than readBytes + outputBytes - 1.
    String code = "addi t4, $6, " + span +
                  "; addi t0, $2, -4; srli t0, t0, 28; bnez t0, 6f; "
                  "slli t0, $2, 2; add t1, $1, t0; addi t1, t1, -1; "
                  "sub t2, t1, $6; addi t3, t0, " +
                  number(4 * p.taps - 1) +
                  "; bltu t2, t3, 6f; "
                  "sub t2, t1, $0; add t3, t3, t0; addi t3, t3, -4; bltu t2, t3, 6f; "
                  "addi $2, $2, -4; ";
    const String acc[] = {"a4", "a5", "a6", "a7"};
    const String sample[] = {"t0", "t1", "t2", "t3"};
    // s1 and a3 allow C.LW. t4 is the end pointer and t6 the product.
    code += "2: lw t0, 0($0); lw t1, 4($0); lw t2, 8($0); mv s1, $6; ";
    code += "li a4, " + number(p.bias) + "; mv a5, a4; mv a6, a4; mv a7, a4; 3: ";
    for (int k = 0; k < 4; ++k) {
        code += "lw a3, " + number(4 * k) + "(s1); lw " + sample[(k + 3) % 4] + ", " + number(4 * k + 12) + "($0); ";
        for (int j = 0; j < 4; ++j) {
            code += "mul t6, " + sample[(k + j) % 4] + ", a3; add " + acc[j] + ", " + acc[j] + ", t6; ";
        }
    }
    code += "addi s1, s1, 16; addi $0, $0, 16; bne s1, t4, 3b; ";
    for (int j = 0; j < 4; ++j) {
        if (p.shift) code += "srli " + acc[j] + ", " + acc[j] + ", " + number(p.shift) + "; ";
        code += "sw " + acc[j] + ", " + number(4 * j) + "($1); ";
    }
    // The inner loop advanced the input by K words. Advance by four net.
    if (p.taps != 4) code += "addi $0, $0, " + number(16 - 4 * p.taps) + "; ";
    code += "addi $1, $1, 16; addi $2, $2, -4; bgez $2, 2b; addi $2, $2, 4; beqz $2, 9f; ";
    // Compact scalar loop for aliasing, short input and one to three tails.
    code += "6: bnez $2, 7f; li $2, 1; 7: mv s1, $6; li a4, " + number(p.bias) +
            "; "
            "8: lw t0, 0($0); lw a3, 0(s1); addi $0, $0, 4; mul t6, t0, a3; "
            "addi s1, s1, 4; add a4, a4, t6; bne s1, t4, 8b; ";
    if (p.shift) code += "srli a4, a4, " + number(p.shift) + "; ";
    return code + "sw a4, 0($1); addi $0, $0, " + number(4 - 4 * p.taps) +
           "; addi $1, $1, 4; addi $2, $2, -1; bnez $2, 7b; 9:";
}

// For a guarded comparison of two array elements, forward the loaded
// value along with the selected index. The bypass path also reads the
// default element, so it is safe to hoist that load above the guard.
// Do not speculate the second load, which may be beyond the array.
inline void forward_selected_words(Function& f) {
    using namespace WordLoops;
    auto word = [](Inst* i) { return i->op == Op::Load && i->ty == Ty::I32 && i->mem == Ty::I32; };
    const usize original = f.blocks.size();
    for (usize k = 0; k < original; ++k) {
        Block* join = f.blocks[k];
        if (join->preds.size() != 2 || join->count_leading(Op::Phi) != 1) continue;
        Block *test = join->preds[0], *choose = join->preds[1];
        if (test == join || choose == join || test == choose || choose->preds.size() != 1 || choose->preds[0] != test ||
            choose->terminator()->op != Op::Br || test->terminator()->op != Op::CondBr)
            continue;
        Inst *idx = join->insts[0], *left = idx->ops[0], *sel = idx->ops[1];
        if (idx->ty != Ty::I32 || sel->block != choose || sel->op != Op::Select || sel->ops[2] != left) continue;
        Inst *cmp = sel->ops[0], *right = sel->ops[1];
        if (cmp->op != Op::Ult || cmp->block != choose) continue;
        Inst *a = cmp->ops[0], *b = cmp->ops[1];
        if (!word(a) || !word(b) || a->block != choose || b->block != choose || index_of(a->ops[0]) != left ||
            index_of(b->ops[0]) != right)
            continue;
        Inst* base = a->ops[0]->ops[0];
        if (b->ops[0]->ops[0] != base || base->block == choose) continue;
        bool clean = true;
        for (Inst* i : choose->insts)
            if (i != a && i != b && i != choose->terminator() && !is_pure(i->op)) clean = false;
        Inst* reload = nullptr;
        for (Inst* i : join->insts) {
            if (i == idx) continue;
            if (word(i)) {
                if (index_of(i->ops[0]) == idx && i->ops[0]->ops[0] == base) reload = i;
                break;
            }
            if (!is_pure(i->op)) break;
        }
        if (!clean || !reload || a->align() < 4 || reload->align() < 4) continue;
        auto ib = IRBuilder(f).before_terminator(test);
        Inst* ext = ib.make(Op::ZExt, Ty::I64, {left});
        Inst* off = ib.make(Op::Shl, Ty::I64, {ext, ib.constant(Ty::I64, 2)});
        Inst* addr = ib.make(Op::Add, Ty::I64, {base, off});
        Inst* first = ib.load(Ty::I32, Ty::I32, addr);
        first->set_align(4);
        // ILP32 byte addresses wrap modulo 2^32 even for a wrapping index.
        if (left->op == Op::Add && right->op == Op::Add && left->ops[0] == right->ops[0] && left->ops[1]->is_const() &&
            right->ops[1]->is_const() && u32(right->ops[1]->imm) == u32(left->ops[1]->imm) + 1)
            set_operand(b, 0, IRBuilder(f).before(b).offset(addr, 4));
        // Both phis must use the same branch. Separate selects can
        // otherwise produce two comparisons on base RV32IMC.
        Block* fallback = f.new_block();
        test->succs.replace(join, fallback);
        fallback->preds = {test, choose};
        IRBuilder(f, fallback).end(nullptr, join);
        choose->take_last();
        IRBuilder(f, choose).end(cmp, join, fallback);
        join->preds.set(0, fallback);
        set_operand(idx, 1, right);
        Inst* paired = IRBuilder(f).after_phis(join).make(Op::Phi, Ty::I32, {first, b});
        Replacer repl(f);
        repl.set(a, first);
        repl.set(reload, paired);
        repl.apply(f);
    }
    if (f.blocks.size() != original) {
        eliminate_dead_code(f);
        compute_rpo(f);
        compute_dominators(f);
        compute_loop_depth(f);
    }
}
} // namespace Ftl::Backend::MCU
