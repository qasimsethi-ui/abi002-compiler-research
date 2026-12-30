#ifndef ABI002_CONTRACT_H
#define ABI002_CONTRACT_H
#include <stddef.h>
#include <stdint.h>

typedef struct {
    uint64_t address;
    uint64_t length;
    uint32_t flags;
    uint32_t reserved;
} AbiRegion;

uint64_t abi002_add(uint64_t a, uint64_t b);
int32_t abi002_sum_buffer(const uint8_t *data, size_t length, uint64_t *out);
int32_t abi002_region_validate(const AbiRegion *region, uint64_t limit);
#endif
