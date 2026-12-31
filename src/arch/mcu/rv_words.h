// MIT License, see LICENSE
#pragma once
#include "arch/mcu/word_loops.h"

namespace Ftl::Backend::MCU {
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

} // namespace Ftl::Backend::MCU
