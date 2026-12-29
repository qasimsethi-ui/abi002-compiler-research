#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
mkdir -p evidence
build_log=evidence/build.log
: > "$build_log"
: > evidence/repeat-hashes.txt

# Run a build command. Record the command, its output and its exit code.
run() {
  local rc=0
  printf '+ %s\n' "$*" >> "$build_log"
  "$@" >> "$build_log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  if [[ "$rc" -ne 0 ]]; then cat "$build_log"; fi
  return "$rc"
}

# Run a test program. Save its output in its own log, and record its exit code.
run_test() {
  local log=$1 rc=0
  shift
  printf '+ %s > %s\n' "$*" "$log" >> "$build_log"
  "$@" > "$log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  cat "$log"
  return "$rc"
}

rustc -vV > evidence/rust-version.txt
cc --version | head -n 1 > evidence/c-version.txt
git rev-parse HEAD > evidence/commit.txt
printf 'run_id=%s\ncommit=%s\n' "${GITHUB_RUN_ID:-local}" "${GITHUB_SHA:-$(git rev-parse HEAD)}" > evidence/identity.txt
for build in a b; do
  mkdir -p "evidence/$build"
  run cc -std=c11 -O0 -c fixtures/abi002_c.c -o "evidence/$build/abi002_c.o"
  run cc -std=c11 -O0 fixtures/abi002_layout.c -o "evidence/$build/c_layout"
  run rustc --edition=2024 -C opt-level=0 fixtures/abi002_rust_calls_c.rs -C link-arg="evidence/$build/abi002_c.o" -o "evidence/$build/rust_calls_c"
  run rustc --edition=2024 -C opt-level=0 --crate-type staticlib fixtures/abi002_rust_export.rs -o "evidence/$build/librust_export.a"
  run cc -std=c11 -O0 fixtures/abi002_c_calls_rust.c "evidence/$build/librust_export.a" -ldl -lpthread -lm -o "evidence/$build/c_calls_rust"
done
run_test evidence/c-layout.log evidence/a/c_layout
run_test evidence/rust-c.log evidence/a/rust_calls_c
run_test evidence/c-rust.log evidence/a/c_calls_rust
for f in abi002_c.o c_layout rust_calls_c librust_export.a c_calls_rust; do
  h1=$(sha256sum "evidence/a/$f" | cut -d ' ' -f1)
  h2=$(sha256sum "evidence/b/$f" | cut -d ' ' -f1)
  printf '%s %s %s\n' "$f" "$h1" "$h2" >> evidence/repeat-hashes.txt
  if [[ "$h1" != "$h2" ]]; then echo "FAIL repeat build: $f"; exit 1; fi
done
# The .comment section names the tools that made each program. This includes LLD if rustc used it.
{
  printf 'system linker: %s\n' "$(ld -v)"
  for f in rust_calls_c c_calls_rust; do
    printf '== %s\n' "$f"
    readelf -p .comment "evidence/a/$f"
  done
} > evidence/linker-version.txt
readelf -h evidence/a/rust_calls_c > evidence/elf-header.txt
nm -g evidence/a/librust_export.a > evidence/symbols.txt
nm -g evidence/a/abi002_c.o > evidence/c-symbols.txt
for f in rust_calls_c c_calls_rust; do
  printf '== %s\n' "$f"
  readelf -d "evidence/a/$f"
done > evidence/dependencies.txt
sha256sum evidence/a/* > evidence/hashes.sha256
printf 'PASS repeat-build hashes\n' | tee evidence/repeat.log
# Hash all the evidence. Do not write to evidence/ after this step.
find evidence -type f ! -name evidence-manifest.sha256 -print0 | sort -z | xargs -0 sha256sum > evidence/evidence-manifest.sha256
python3 scripts/validate_qualification.py evidence
