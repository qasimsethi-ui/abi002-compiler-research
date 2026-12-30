#include <stdint.h>
#include <stdio.h>

extern uint64_t rust_add(uint64_t, uint64_t);

int main(void) {
    if (rust_add(10, 20) != 30) return 1;
    puts("PASS c-to-rust");
    return 0;
}
