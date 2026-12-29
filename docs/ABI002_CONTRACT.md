# ABI-002 function contract

This contract applies to the C functions in `fixtures/abi002_c.c` and to the Rust functions in `fixtures/abi002_rust_export.rs`.

## Results and errors

| Function | Success | Error |
|---|---|---|
| `abi002_add`, `abi002_rust_add` | Returns `a + b` modulo 2^64. | None. |
| `abi002_sum_buffer`, `abi002_rust_sum` | Returns 0 and writes the sum of the bytes to the output. A length of 0 gives the sum 0, and the data pointer can then be null. | Returns -1 if the output pointer is null, if the data pointer is null and the length is not 0, or if the sum overflows. |
| `abi002_region_validate`, `abi002_rust_region` | Returns 0 if `address + length` is not more than `limit`. | Returns -1 if the region pointer is null, if `address` is more than `limit`, or if `length` is more than `limit - address`. |

- The buffer functions do not write to the output when they return -1.
- The functions do not use `errno`.
- Region validation ignores `flags` and `reserved`.

## Ownership and pointer lifetime

- The caller owns all memory. The functions borrow it only during the call.
- The functions do not allocate memory, free memory or keep a pointer after they return.
- A non-null data pointer must point to at least `length` readable bytes.
- A non-null output or region pointer must be valid and correctly aligned.
- The functions cannot detect an invalid non-null pointer. That is undefined behavior.

## Unwinding

A Rust panic must not cross into C. All exports use `extern "C"`, so a panic stops the process and does not unwind into the caller. The tests do not exercise this behavior.

## Limits

The tests check only the cases in the fixtures. They do not prove general memory safety.
