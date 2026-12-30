/* Calls the Blood library. blood build writes blood_export.h, which declares the functions and AbiRegion. */
#include <stdalign.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include "blood_export.h"

/* Blood adds its namespace to the name of the structure. */
typedef blood_export_AbiRegion AbiRegion;

_Static_assert(sizeof(AbiRegion) == 24 && alignof(AbiRegion) == 8, "size and alignment");
_Static_assert(offsetof(AbiRegion, address) == 0 && offsetof(AbiRegion, length) == 8, "address and length");
_Static_assert(offsetof(AbiRegion, flags) == 16 && offsetof(AbiRegion, reserved) == 20, "flags and reserved");

static int bad;
/* A trap in Blood returns zero, so check the trap code after each call. */
static void check(int ok, int line) {
    if (blood_last_trap_code() != 0) { printf("FAIL line %d: trap: %s\n", line, blood_last_trap_msg()); bad++; }
    else if (!ok) { printf("FAIL line %d\n", line); bad++; }
}
#define CHECK(x) check((x), __LINE__)

int main(void) {
    const uint8_t b[] = {1, 2, 3, 255};
    uint64_t out = 999;
    CHECK(abi_blood_add(10, 20) == 30);
    CHECK(abi_blood_add(UINT64_MAX, 1) == 0);
    CHECK(abi_blood_sum(b, sizeof b, &out) == 0 && out == 261);
    CHECK(abi_blood_sum(NULL, 0, &out) == 0 && out == 0);
    out = 777;
    CHECK(abi_blood_sum(NULL, 1, &out) == -1 && out == 777);
    CHECK(abi_blood_sum(b, sizeof b, NULL) == -1);
    AbiRegion r = {10, 20, 0, 0}, above = {31, 0, 0, 0}, marked = {11, 22, 33, 44};
    CHECK(abi_blood_region(&r, 30) == 0);
    CHECK(abi_blood_region(&r, 29) == -1);
    CHECK(abi_blood_region(&above, 30) == -1);
    CHECK(abi_blood_region(NULL, 30) == -1);
    CHECK(abi_blood_probe(&marked, 0) == 11);
    CHECK(abi_blood_probe(&marked, 1) == 22);
    CHECK(abi_blood_probe(&marked, 2) == 33);
    CHECK(abi_blood_probe(&marked, 3) == 44);
    if (bad) return 1;
    puts("PASS c-blood layout buffers region");
    return 0;
}
