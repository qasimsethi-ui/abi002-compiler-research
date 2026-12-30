/* Calls the Rattle library. */
#include <stdalign.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include "abi002_contract.h"

_Static_assert(sizeof(AbiRegion) == 24 && alignof(AbiRegion) == 8, "size and alignment");
_Static_assert(offsetof(AbiRegion, address) == 0 && offsetof(AbiRegion, length) == 8, "address and length");
_Static_assert(offsetof(AbiRegion, flags) == 16 && offsetof(AbiRegion, reserved) == 20, "flags and reserved");

extern uint64_t abi_rattle_add(uint64_t a, uint64_t b);
extern int32_t abi_rattle_sum(const uint8_t *data, size_t length, uint64_t *out);
extern int32_t abi_rattle_region(const AbiRegion *region, uint64_t limit);
extern uint64_t abi_rattle_probe(const AbiRegion *region, uint32_t field);

static int bad;
static void check(int ok, int line) {
    if (!ok) { printf("FAIL line %d\n", line); bad++; }
}
#define CHECK(x) check((x), __LINE__)

int main(void) {
    const uint8_t b[] = {1, 2, 3, 255};
    uint64_t out = 999;
    CHECK(abi_rattle_add(10, 20) == 30);
    CHECK(abi_rattle_add(UINT64_MAX, 1) == 0);
    CHECK(abi_rattle_sum(b, sizeof b, &out) == 0 && out == 261);
    CHECK(abi_rattle_sum(NULL, 0, &out) == 0 && out == 0);
    out = 777;
    CHECK(abi_rattle_sum(NULL, 1, &out) == -1 && out == 777);
    CHECK(abi_rattle_sum(b, sizeof b, NULL) == -1);
    AbiRegion r = {10, 20, 0, 0}, above = {31, 0, 0, 0}, marked = {11, 22, 33, 44};
    CHECK(abi_rattle_region(&r, 30) == 0);
    CHECK(abi_rattle_region(&r, 29) == -1);
    CHECK(abi_rattle_region(&above, 30) == -1);
    CHECK(abi_rattle_region(NULL, 30) == -1);
    CHECK(abi_rattle_probe(&marked, 0) == 11);
    CHECK(abi_rattle_probe(&marked, 1) == 22);
    CHECK(abi_rattle_probe(&marked, 2) == 33);
    CHECK(abi_rattle_probe(&marked, 3) == 44);
    if (bad) return 1;
    puts("PASS c-rattle layout buffers region");
    return 0;
}
