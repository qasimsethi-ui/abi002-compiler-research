# ABI-002 mandatory pass criteria (Rust/C only)

These criteria come from ABI Research Package v12. The last column names the evidence in the `abi002-extended-evidence` artifact.

ABI-002 is accepted only if ALL mandatory gates below PASS in the SAME recorded Linux x86-64 run of `abi002-qualification.yml`, and an independent reviewer signs off.

| Gate | Requirement | Evidence |
|---|---|---|
| 1. Environment | Rust, GCC, linker and target versions captured; no missing prerequisites. | `rust-version.txt`, `c-version.txt`, `linker-version.txt` |
| 2. Build | Rust->C and C->Rust compile and link with zero exit status. | `build.log` |
| 3. Execution | Both directions run and match the contract for wrapping addition, valid buffers, invalid arguments and region validation. | `rust-c.log`, `c-rust.log`, `build.log` |
| 4. Layout | `AbiRegion` size=24, alignment=8, offsets=0/8/16/20 confirmed on both sides; struct-by-pointer interoperability inspected. By-value passing is OUT OF SCOPE. | `c-layout.log`, `rust-c.log`, `c-rust.log` |
| 5. Symbols | Expected C and Rust exports present; ELF x86-64 and runtime dependencies inspected. | `c-symbols.txt`, `symbols.txt`, `elf-header.txt`, `dependencies.txt` |
| 6. Evidence | Full commands, exit codes, toolchain versions, logs and SHA-256 hashes saved and attached to the CI run. | `build.log`, `evidence-manifest.sha256`, `hashes.sha256` |
| 7. Safety review | Ownership and error contracts recorded; no claim of full memory safety or formal proof based on runtime tests. | [ABI002_CONTRACT.md](ABI002_CONTRACT.md), [PROVENANCE.md](PROVENANCE.md) |

## Result rules

- A mandatory test that fails: FAIL.
- A missing compiler or missing infrastructure: BLOCKED.
- A test that did not run: NOT_RUN.
- A mandatory test that was skipped: NOT_ACCEPTED.

Blood and Rattle are independent gates. They do not block Rust/C ABI-002.

## Function coverage

| Function | C implementation, called from Rust | Rust implementation, called from C |
|---|---|---|
| Addition | `abi002_add` | `abi002_rust_add` |
| Buffer sum | `abi002_sum_buffer` | `abi002_rust_sum` |
| Region validation | `abi002_region_validate` | `abi002_rust_region` |

These are the three functions of the ABI-001 contract header (`abi_contract.h` in v12). No separate ABI-001 oracle document exists. The reference is that header, its C implementation and [ABI002_CONTRACT.md](ABI002_CONTRACT.md).

## Known test limits

- The buffer functions return -1 if the sum overflows `uint64_t`. No test exercises this check, because it needs a buffer of more than 2^56 bytes.
- The tests do not pass invalid non-null pointers, because that is undefined behavior.
