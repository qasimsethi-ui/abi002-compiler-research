#!/usr/bin/env bash
# Runs the extended ABI-002 Rust/C qualification. Run it from the repository root.
set -euo pipefail
export LC_ALL=C
ev=evidence
build_log=$ev/build.log
source scripts/evidence_lib.sh

outputs=(abi002_c.o c_layout rust_calls_c librust_export.a c_calls_rust)
programs=(rust_calls_c c_calls_rust)

# Build all the outputs in one folder.
build_all() {
  local out=$1
  mkdir -p "$out"
  run cc -std=c11 -O0 -c fixtures/abi002_c.c -o "$out/abi002_c.o"
  run cc -std=c11 -O0 fixtures/abi002_layout.c -o "$out/c_layout"
  run rustc --edition=2024 -C opt-level=0 fixtures/abi002_rust_calls_c.rs -C link-arg="$out/abi002_c.o" -o "$out/rust_calls_c"
  run rustc --edition=2024 -C opt-level=0 --crate-type staticlib fixtures/abi002_rust_export.rs -o "$out/librust_export.a"
  run cc -std=c11 -O0 fixtures/abi002_c_calls_rust.c "$out/librust_export.a" -ldl -lpthread -lm -o "$out/c_calls_rust"
}

# Compare the hashes of the two builds.
compare_builds() {
  local f h1 h2
  for f in "${outputs[@]}"; do
    h1=$(sha256sum "$ev/a/$f" | cut -d ' ' -f1)
    h2=$(sha256sum "$ev/b/$f" | cut -d ' ' -f1)
    printf '%s %s %s\n' "$f" "$h1" "$h2" >> "$ev/repeat-hashes.txt"
    if [[ "$h1" != "$h2" ]]; then echo "FAIL repeat build: $f"; exit 1; fi
  done
}

mkdir -p "$ev"
: > "$build_log"
: > "$ev/repeat-hashes.txt"
rustc -vV > "$ev/rust-version.txt"
cc --version | head -n 1 > "$ev/c-version.txt"
git rev-parse HEAD > "$ev/commit.txt"
write_identity

build_all "$ev/a"
build_all "$ev/b"
run_test c-layout.log "$ev/a/c_layout"
run_test rust-c.log "$ev/a/rust_calls_c"
run_test c-rust.log "$ev/a/c_calls_rust"
compare_builds

# The .comment section names the tools that made each program. This includes LLD if rustc used it.
{
  printf 'system linker: %s\n' "$(ld -v)"
  elf_report --string-dump=.comment "$ev/a" "${programs[@]}"
} > "$ev/linker-version.txt"
readelf -h "$ev/a/rust_calls_c" > "$ev/elf-header.txt"
nm -g "$ev/a/librust_export.a" > "$ev/symbols.txt"
nm -g "$ev/a/abi002_c.o" > "$ev/c-symbols.txt"
elf_report -d "$ev/a" "${programs[@]}" > "$ev/dependencies.txt"
sha256sum "$ev"/a/* > "$ev/hashes.sha256"
printf 'PASS repeat-build hashes\n' | tee "$ev/repeat.log"

write_manifest
python3 scripts/validate_qualification.py evidence
