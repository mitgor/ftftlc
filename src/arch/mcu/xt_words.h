// MIT License, see LICENSE
#pragma once
#include "arch/mcu/word_loops.h"

namespace Ftl::Backend::MCU {

// Take the four-byte snapshot before any write. The next independent
// address calculation separates a bin load from its increment. Do not
// hoist bin loads across stores, even when the keys appear independent.
inline String xt_bytes() {
    return "bnez $1, 1f\\0Amovi.n $1, 1\\0A1: j 2f\\0A.p2align 2\\0A"
           "2: mov.n $2, $10\\0Aloop $1, 3f\\0A"
           "l8ui $3, $0, 0\\0Al8ui $4, $0, 1\\0Al8ui $5, $0, 2\\0Al8ui $6, $0, 3\\0A"
           "addx4 $3, $3, $2\\0Al32i.n $7, $3, 0\\0Aaddx4 $4, $4, $2\\0A"
           "addi.n $7, $7, 1\\0As32i.n $7, $3, 0\\0Al32i.n $7, $4, 0\\0A"
           "addx4 $5, $5, $2\\0Aaddi.n $7, $7, 1\\0As32i.n $7, $4, 0\\0A"
           "l32i.n $7, $5, 0\\0Aaddx4 $6, $6, $2\\0Aaddi.n $7, $7, 1\\0A"
           "s32i.n $7, $5, 0\\0Al32i.n $7, $6, 0\\0Aaddi.n $0, $0, 4\\0A"
           "addi.n $7, $7, 1\\0As32i.n $7, $6, 0\\0A3:";
}

// $0..$3 are read/write cursors x, y, count, w. Four independent sums
// live in $4..$7 and a rotating window in $8..$11. $12 holds a weight
// and $13 holds the loop count until LOOP takes it, then each product.
inline String xt_window(const WordLoops::Plan& p) {
    auto number = [](int v) { return std::to_string(v); };
    auto reg = [&](int v) { return "$" + number(v); };
    auto shift = [&](String r) -> String {
        if (!p.shift) return "";
        if (p.shift < 16) return "srli " + r + ", " + r + ", " + number(p.shift) + "\\0A";
        return "extui " + r + ", " + r + ", " + number(p.shift) + ", " + number(32 - p.shift) + "\\0A";
    };
    // Unsigned distance from read base to last output byte must be
    // at least the sum of the two lengths minus one. The count check
    // also excludes short inputs and overflow in the combined lengths.
    // Align the tile once. Three narrow loads, MOVI, three narrow
    // moves, MOVI.N and LOOP put LBEG 20 bytes from the tile start.
    String code = "addi $4, $2, -4\\0Aextui $4, $4, 28, 4\\0Abnez $4, 1f\\0A"
                  "addx4 $5, $2, $1\\0Aaddi.n $5, $5, -1\\0Asub $6, $5, $3\\0A"
                  "slli $4, $2, 2\\0Aaddi $7, $4, " +
                  number(4 * p.taps - 1) +
                  "\\0A"
                  "bltu $6, $7, 1f\\0Asub $6, $5, $0\\0Aadd.n $7, $7, $4\\0Aaddi $7, $7, -4\\0A"
                  "bgeu $6, $7, 2f\\0A1: j 6f\\0A2: addi $2, $2, -4\\0A"
                  "j 3f\\0A.p2align 2\\0A3: l32i.n $8, $0, 0\\0Al32i.n $9, $0, 4\\0Al32i.n $10, $0, 8\\0A"
                  "movi $4, " +
                  number(p.bias) +
                  "\\0Amov.n $5, $4\\0Amov.n $6, $4\\0Amov.n $7, $4\\0A"
                  "movi.n $13, " +
                  number(p.taps / 4) + "\\0Aloop $13, 5f\\0A";
    for (int k = 0; k < 4; ++k) {
        code += "l32i.n $12, $3, " + number(4 * k) + "\\0Al32i.n " + reg(8 + (k + 3) % 4) + ", $0, " +
                number(12 + 4 * k) + "\\0A";
        // The oldest sample dies on the first multiply. Use its
        // register as a second product slot to separate MUL and ADD.
        String oldest = reg(8 + k);
        for (int j = 0; j < 4; j += 2) {
            String a = reg(4 + j), b = reg(5 + j);
            code += "mull " + oldest + ", " + reg(8 + (k + j) % 4) +
                    ", $12\\0A"
                    "mull $13, " +
                    reg(8 + (k + j + 1) % 4) +
                    ", $12\\0A"
                    "add.n " +
                    a + ", " + a + ", " + oldest +
                    "\\0A"
                    "add.n " +
                    b + ", " + b + ", $13\\0A";
        }
    }
    code += "addi $0, $0, 16\\0Aaddi $3, $3, 16\\0A5: ";
    for (int j = 0; j < 4; ++j)
        code += shift(reg(4 + j)) + "s32i.n " + reg(4 + j) + ", $1, " + number(j * 4) + "\\0A";
    if (p.taps != 4) code += "addi $0, $0, " + number(16 - 4 * p.taps) + "\\0A";
    code += "addi $3, $3, " + number(-4 * p.taps) +
            "\\0Aaddi $1, $1, 16\\0A"
            "addi $2, $2, -4\\0Abgez $2, 3b\\0Aaddi.n $2, $2, 4\\0Abeqz $2, 10f\\0A";
    // Scalar fallback reads each complete window before its store.
    // The source is post-tested and runs once even with a zero bound.
    code += "6: bnez $2, 7f\\0Amovi.n $2, 1\\0A7: mov.n $5, $3\\0Amovi $4, " + number(p.bias) +
            "\\0A"
            "j 8f\\0A.p2align 2\\0A8: movi.n $6, " +
            number(p.taps) +
            "\\0Aloop $6, 9f\\0A"
            "l32i.n $7, $0, 0\\0Al32i.n $8, $5, 0\\0Aaddi.n $0, $0, 4\\0A"
            "mull $7, $7, $8\\0Aaddi.n $5, $5, 4\\0Aadd.n $4, $4, $7\\0A9: ";
    return code + shift("$4") + "s32i.n $4, $1, 0\\0Aaddi $0, $0, " + number(4 - 4 * p.taps) +
           "\\0A"
           "addi.n $1, $1, 4\\0Aaddi.n $2, $2, -1\\0Abnez $2, 7b\\0A10:";
}
} // namespace Ftl::Backend::MCU
