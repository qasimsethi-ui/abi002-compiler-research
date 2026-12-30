#!/usr/bin/env bash
# Runs the Blood/C tests. Needs a verified Blood v0.0.25 on PATH, and the upstream source in BLOOD_UPSTREAM.
set -euo pipefail
export LC_ALL=C BLOOD_OFFLINE=1
root=$PWD
ev=$root/evidence
build_log=$ev/build.log
mkdir -p "$ev/bin"
: > "$build_log"

# Run a command. Record the command, its output and its exit code.
run() {
  local rc=0
  printf '+ %s\n' "$*" >> "$build_log"
  "$@" >> "$build_log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  if [[ "$rc" -ne 0 ]]; then cat "$build_log"; fi
  return "$rc"
}

# Run a test. Save its output in its own log, and record its exit code.
run_test() {
  local log=$1 rc=0
  shift
  printf '+ %s > %s\n' "$*" "$log" >> "$build_log"
  "$@" > "$ev/$log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  cat "$ev/$log"
  return "$rc"
}

blood --version | tee "$ev/blood-version.txt"
clang --version > "$ev/c-version.txt"
ld -v > "$ev/linker-version.txt"
printf 'run_id=%s\ncommit=%s\n' "${GITHUB_RUN_ID:-local}" "${GITHUB_SHA:-$(git rev-parse HEAD)}" > "$ev/identity.txt"

work=$(mktemp -d)
cp -r fixtures/blood_calls_c fixtures/blood_export "$work/"
cp fixtures/abi002_c.c fixtures/abi002_contract.h "$work/blood_calls_c/"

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
for f in blood_calls_c c_calls_blood; do
  printf '== %s\n' "$f"; readelf -h "$ev/bin/$f"
done > "$ev/elf-header.txt"
for f in blood_calls_c c_calls_blood; do
  printf '== %s\n' "$f"; readelf -d "$ev/bin/$f"
done > "$ev/dependencies.txt"
nm -g "$ev/bin/libblood_export.a" > "$ev/symbols.txt"
# Hash all the evidence. Do not write to evidence/ after this step.
(cd "$root" && find evidence -type f ! -name evidence-manifest.sha256 -print0 | sort -z | xargs -0 sha256sum) > "$ev/evidence-manifest.sha256"
python3 scripts/validate_blood_c.py evidence
