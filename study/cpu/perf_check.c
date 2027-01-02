// MIT License, see LICENSE
// Count two retired instructions per iteration on Linux x86-64.
void check(int n) {
    __asm__ volatile ("1: dec %0; jnz 1b" : "+r"(n) : : "cc");
}
