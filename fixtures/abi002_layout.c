#include "abi002_contract.h"
#include <stdalign.h>
#include <stddef.h>
#include <stdio.h>

int main(void) {
    printf("size=%zu align=%zu address=%zu length=%zu flags=%zu reserved=%zu\n",
           sizeof(AbiRegion), alignof(AbiRegion),
           offsetof(AbiRegion, address), offsetof(AbiRegion, length),
           offsetof(AbiRegion, flags), offsetof(AbiRegion, reserved));
    return !(sizeof(AbiRegion) == 24 && alignof(AbiRegion) == 8 &&
             offsetof(AbiRegion, address) == 0 && offsetof(AbiRegion, length) == 8 &&
             offsetof(AbiRegion, flags) == 16 && offsetof(AbiRegion, reserved) == 20);
}
