#include "abi002_contract.h"
#include <assert.h>
#include <stdalign.h>
#include <stddef.h>
#include <stdio.h>

extern uint64_t abi002_rust_add(uint64_t, uint64_t);
extern int32_t abi002_rust_sum(const uint8_t *, size_t, uint64_t *);
extern int32_t abi002_rust_region(const AbiRegion *, uint64_t);

int main(void) {
    assert(sizeof(AbiRegion) == 24 && alignof(AbiRegion) == 8);
    assert(offsetof(AbiRegion, flags) == 16 && offsetof(AbiRegion, reserved) == 20);

    assert(abi002_rust_add(10, 20) == 30);
    assert(abi002_rust_add(UINT64_MAX, 1) == 0);

    uint8_t b[] = {1, 2, 3, 255};
    uint64_t out = 999;
    assert(abi002_rust_sum(b, sizeof b, &out) == 0 && out == 261);
    assert(abi002_rust_sum(NULL, 0, &out) == 0 && out == 0);
    out = 777;
    assert(abi002_rust_sum(NULL, 1, &out) == -1 && out == 777);
    assert(abi002_rust_sum(b, sizeof b, NULL) == -1);

    AbiRegion r = {10, 20, 0, 0};
    assert(abi002_rust_region(&r, 30) == 0);
    assert(abi002_rust_region(&r, 29) == -1);
    AbiRegion above = {31, 0, 0, 0};
    assert(abi002_rust_region(&above, 30) == -1);
    assert(abi002_rust_region(NULL, 30) == -1);

    puts("PASS c-rust layout buffers region");
    return 0;
}
