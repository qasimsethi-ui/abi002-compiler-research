# Rattle/C status

**Status: BLOCKED.** The tests are written, but they have never been compiled or run.

Rattle/C is an independent gate. It does not block or qualify Rust/C ABI-002.

**Compiler:** `anthropics/rattle`, commit `3237c1496bb7566637d2bacf51c67d8c984d4e56`. Upstream has no releases, so the compiler must be built from source.

| Gate | Status |
|---|---|
| Compiler build | BLOCKED: no available computer has enough memory and cores |
| Rattle calls C, shared contract | NOT_RUN |
| C calls Rattle, shared contract | NOT_RUN |

The shared contract is [ABI002_CONTRACT.md](ABI002_CONTRACT.md).

## Requirements

- x86-64 Linux with AVX2, `gcc`, `rustup`, Python 3, and Bazelisk installed as `bazel`
- 32 GiB of memory to build the compiler. Upstream measured four to six hours on 12 cores.
- 16 GiB of memory to use the compiler, and at least 10 GB of disk

Free GitHub runners for public repositories have 4 cores, 16 GB of memory and 14 GB of disk. This is not sufficient to build the compiler.

## How to run

```sh
git clone https://github.com/anthropics/rattle.git ~/rattle-src
git -C ~/rattle-src checkout 3237c1496bb7566637d2bacf51c67d8c984d4e56
(cd ~/rattle-src/antt && rustup target add x86_64-unknown-linux-musl)
(cd ~/rattle-src/rattle && ./bootstrap.sh)
RATTLE_SRC=~/rattle-src bash scripts/run_rattle_c.sh
```

Run the last command from the root of this repository. The script writes to `evidence/`, and copies the test packages to `rattle/tests/abi002` in the Rattle checkout.

## Limits

- Expect corrections after the first run, because no compiler has checked the Rattle code.
- A PASS would be a test result and not a proof. The packages use `proved = False`. Rattle takes the contract of a C function as an axiom, and gives no verdict for a program that C calls into.
- Upstream calls Rattle a research preview. It is not maintained and has no security audit.
