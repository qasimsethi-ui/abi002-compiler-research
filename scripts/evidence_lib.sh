# shellcheck shell=bash
# Shared functions for the run_*.sh scripts. Source this file from the repository root.
# Before the first call, set `ev` to the evidence folder and `build_log` to the build log.
# This file only defines functions. It does not create files.

# Print the build log after a failure. Set `failure_lines` to print only the last lines.
show_build_log() {
  if [[ -n "${failure_lines:-}" ]]; then tail -n "$failure_lines" "$build_log"; else cat "$build_log"; fi
}

# Run a command. Record the command, its output and its exit code.
run() {
  local rc=0
  printf '+ %s\n' "$*" >> "$build_log"
  "$@" >> "$build_log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  if [[ "$rc" -ne 0 ]]; then show_build_log; fi
  return "$rc"
}

# Run a test: run_test LOG COMMAND... Save its output in its own log, and record its exit code.
run_test() {
  local log=$1 rc=0
  shift
  printf '+ %s > %s\n' "$*" "$log" >> "$build_log"
  "$@" > "$ev/$log" 2>&1 || rc=$?
  printf 'exit=%s\n' "$rc" >> "$build_log"
  cat "$ev/$log"
  return "$rc"
}

# Record the workflow run and the commit.
write_identity() {
  printf 'run_id=%s\ncommit=%s\n' "${GITHUB_RUN_ID:-local}" "${GITHUB_SHA:-$(git rev-parse HEAD)}" > "$ev/identity.txt"
}

# Print one readelf report for each program: elf_report OPTION FOLDER NAME...
elf_report() {
  local option=$1 folder=$2 name
  shift 2
  for name in "$@"; do
    printf '== %s\n' "$name"
    readelf "$option" "$folder/$name"
  done
}

# Hash all the evidence. Call this from the repository root. Do not write to evidence/ after this step.
write_manifest() {
  find evidence -type f ! -name evidence-manifest.sha256 -print0 | sort -z | xargs -0 sha256sum > evidence/evidence-manifest.sha256
}
