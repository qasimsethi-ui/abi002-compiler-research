#include "abi002_contract.h"
#include <limits.h>
#include <stddef.h>
#include <stdint.h>

uint64_t abi002_add(uint64_t a, uint64_t b) { return a + b; }

int32_t abi002_sum_buffer(const uint8_t *data, size_t n, uint64_t *out) {
    if (!out || (!data && n)) return -1;
    uint64_t sum = 0;
    for (size_t i = 0; i < n; i++) {
        if (UINT64_MAX - sum < data[i]) return -1;
        sum += data[i];
    }
    *out = sum;
    return 0;
}

int32_t abi002_region_validate(const AbiRegion *r, uint64_t limit) {
    if (!r || r->address > limit || r->length > limit - r->address) return -1;
    return 0;
}
