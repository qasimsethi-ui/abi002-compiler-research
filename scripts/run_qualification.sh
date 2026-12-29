#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
mkdir -p evidence
rustc -vV > evidence/rust-version.txt
cc --version | head -n 1 > evidence/c-version.txt
git rev-parse HEAD > evidence/commit.txt
printf 'run_id=%s\ncommit=%s\n' "${GITHUB_RUN_ID:-local}" "${GITHUB_SHA:-$(git rev-parse HEAD)}" > evidence/identity.txt
for build in a b; do
  mkdir -p "evidence/$build"
  cc -std=c11 -O0 -c fixtures/abi002_c.c -o "evidence/$build/abi002_c.o"
  cc -std=c11 -O0 fixtures/abi002_layout.c -o "evidence/$build/c_layout"
  rustc --edition=2024 -C opt-level=0 fixtures/abi002_rust_calls_c.rs -C link-arg="evidence/$build/abi002_c.o" -o "evidence/$build/rust_calls_c"
  rustc --edition=2024 -C opt-level=0 --crate-type staticlib fixtures/abi002_rust_export.rs -o "evidence/$build/librust_export.a"
  cc -std=c11 -O0 fixtures/abi002_c_calls_rust.c "evidence/$build/librust_export.a" -ldl -lpthread -lm -o "evidence/$build/c_calls_rust"
done
"evidence/a/c_layout" | tee evidence/c-layout.log
"evidence/a/rust_calls_c" | tee evidence/rust-c.log
"evidence/a/c_calls_rust" | tee evidence/c-rust.log
for f in abi002_c.o c_layout rust_calls_c librust_export.a c_calls_rust; do
  h1=$(sha256sum "evidence/a/$f" | cut -d ' ' -f1)
  h2=$(sha256sum "evidence/b/$f" | cut -d ' ' -f1)
  printf '%s %s %s\n' "$f" "$h1" "$h2" >> evidence/repeat-hashes.txt
  if [[ "$h1" != "$h2" ]]; then echo "FAIL repeat build: $f"; exit 1; fi
done
readelf -h evidence/a/rust_calls_c > evidence/elf-header.txt
nm -g evidence/a/librust_export.a > evidence/symbols.txt
sha256sum evidence/a/* > evidence/hashes.sha256
printf 'PASS repeat-build hashes\n' | tee evidence/repeat.log
python3 scripts/validate_qualification.py evidence
