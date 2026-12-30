#!/usr/bin/env bash
# Runs the Rattle/C tests. RATTLE_SRC must be a checkout of anthropics/rattle at the pinned commit,
# with a compiler that ./bootstrap.sh built in rattle/build/rattle. See docs/RATTLE_C_STATUS.md.
set -euo pipefail
export LC_ALL=C
pin=3237c1496bb7566637d2bacf51c67d8c984d4e56
root=$PWD
ev=$root/evidence
build_log=$ev/build.log

blocked() { echo "BLOCKED: $1"; exit 2; }
[[ "$(uname -sm)" == "Linux x86_64" ]] || blocked "x86-64 Linux is necessary"
grep -qm1 avx2 /proc/cpuinfo || blocked "AVX2 is necessary"
(( $(awk '/^MemTotal/ {print $2}' /proc/meminfo) >= 15 * 1024 * 1024 )) || blocked "16 GiB of memory is necessary"
for tool in bazel gcc git python3 readelf nm; do command -v "$tool" > /dev/null || blocked "$tool is missing"; done
[[ -n "${RATTLE_SRC:-}" ]] || blocked "RATTLE_SRC is not set"
[[ "$(git -C "$RATTLE_SRC" rev-parse HEAD)" == "$pin" ]] || blocked "RATTLE_SRC is not at commit $pin"
[[ -x "$RATTLE_SRC/rattle/build/rattle" ]] || blocked "build/rattle is missing. Run ./bootstrap.sh first"
[[ ! -e "$ev" ]] || blocked "evidence/ exists. Move it first"
mkdir -p "$ev/bin"
: > "$build_log"

# Run a command. Record the command, its output and its exit code.
run() {
  local rc=0
  printf '+ %s\n' "$*" >> "$build_log"
  "$@" >> "$build_log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  if [[ "$rc" -ne 0 ]]; then tail -n 100 "$build_log"; fi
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

printf '%s\n' "$pin" > "$ev/rattle-source-revision.txt"
sha256sum "$RATTLE_SRC/rattle/build/rattle" | cut -d ' ' -f1 > "$ev/rattle-compiler.sha256"
gcc --version | head -n 1 > "$ev/c-version.txt"
ld -v > "$ev/linker-version.txt"
printf 'run_id=%s\ncommit=%s\n' "${GITHUB_RUN_ID:-local}" "$(git rev-parse HEAD)" > "$ev/identity.txt"

pkg=$RATTLE_SRC/rattle/tests/abi002
rm -rf "$pkg"
cp -r fixtures/rattle_c "$pkg"
mv "$pkg/layout_probe.c" "$pkg/calls_c/"
mv "$pkg/rattle_c_host.c" "$pkg/export/"
cp fixtures/abi002_c.c fixtures/abi002_contract.h "$pkg/calls_c/"
cp fixtures/abi002_contract.h "$pkg/export/"

cd "$RATTLE_SRC/rattle"
targets=(//tests/abi002/calls_c:abi002_calls_c //tests/abi002/export:abi002_c_calls_rattle)
run bazel build "${targets[@]}"
for target in "${targets[@]}"; do
  file=$(bazel cquery --output=files "$target" 2> /dev/null | head -n 1)
  cp -L "$file" "$ev/bin/${target##*:}"
done
run_test rattle-c.log "$ev/bin/abi002_calls_c"
run_test c-rattle.log "$ev/bin/abi002_c_calls_rattle"

cd "$root"
for f in abi002_calls_c abi002_c_calls_rattle; do
  printf '== %s\n' "$f"; readelf -h "$ev/bin/$f"
done > "$ev/elf-header.txt"
for f in abi002_calls_c abi002_c_calls_rattle; do
  printf '== %s\n' "$f"; readelf -d "$ev/bin/$f"
done > "$ev/dependencies.txt"
# Hash all the evidence. Do not write to evidence/ after this step.
find evidence -type f ! -name evidence-manifest.sha256 -print0 | sort -z | xargs -0 sha256sum > evidence/evidence-manifest.sha256
python3 scripts/validate_rattle_c.py evidence
