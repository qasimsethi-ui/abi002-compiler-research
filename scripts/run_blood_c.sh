#!/usr/bin/env bash
# Runs the Blood/C tests. Needs a verified Blood v0.0.25 on PATH, and the upstream source in BLOOD_UPSTREAM.
set -euo pipefail
export LC_ALL=C BLOOD_OFFLINE=1
root=$PWD
ev=$root/evidence
build_log=$ev/build.log
source scripts/evidence_lib.sh

programs=(blood_calls_c c_calls_blood)

mkdir -p "$ev/bin"
: > "$build_log"

blood --version | tee "$ev/blood-version.txt"
clang --version > "$ev/c-version.txt"
ld -v > "$ev/linker-version.txt"
write_identity

work=$(mktemp -d)
cp -r fixtures/blood_calls_c fixtures/blood_export "$work/"
cp fixtures/abi002_c.c fixtures/abi002_contract.h fixtures/layout_probe.c "$work/blood_calls_c/"

# Check both programs first, so that one run shows the errors of both.
checks=0
for pkg in blood_calls_c blood_export; do
  cd "$work/$pkg"
  run blood check || checks=1
done
[[ "$checks" -eq 0 ]]

cd "$work/blood_calls_c"
run_test blood-c-test.log blood test
run blood build blood_calls_c.main -o "$ev/bin/blood_calls_c"
run_test blood-c.log "$ev/bin/blood_calls_c"

cd "$work/blood_export"
run blood build blood_export --emit staticlib --emit-header "$ev/bin/blood_export.h" -o "$ev/bin/libblood_export.a"
run clang -std=c11 -Wall -Wextra -Werror -I "$ev/bin" "$root/fixtures/blood_c_host.c" "$ev/bin/libblood_export.a" -pthread -ldl -lm -o "$ev/bin/c_calls_blood"
run_test c-blood.log "$ev/bin/c_calls_blood"

# The upstream example is a smoke test. It does not qualify the contract.
git -C "$BLOOD_UPSTREAM" rev-parse HEAD > "$ev/blood-source-revision.txt"
cp -r "$BLOOD_UPSTREAM/examples/c-library" "$work/smoke"
cd "$work/smoke"
run_test smoke-test.log blood test
run_test smoke-run.log blood run

cd "$root"
elf_report -h "$ev/bin" "${programs[@]}" > "$ev/elf-header.txt"
elf_report -d "$ev/bin" "${programs[@]}" > "$ev/dependencies.txt"
nm -g "$ev/bin/libblood_export.a" > "$ev/symbols.txt"

write_manifest
python3 scripts/validate_blood_c.py evidence
