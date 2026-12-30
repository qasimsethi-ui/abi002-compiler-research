#include "abi002_contract.h"
uint64_t layout_probe(const AbiRegion *r, uint32_t field);
/* Reads one field at the offset that C uses. */
uint64_t layout_probe(const AbiRegion *r, uint32_t field) {
    switch (field) {
        case 0: return r->address;
        case 1: return r->length;
        case 2: return r->flags;
        case 3: return r->reserved;
        default: return UINT64_MAX;
    }
}
