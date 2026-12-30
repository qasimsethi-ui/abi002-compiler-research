#!/usr/bin/env python3
"""Checks the extended ABI-002 Rust/C evidence. Stops at the first problem."""
import re

import evidence_checks as checks

REQUIRED = [
    'identity.txt', 'commit.txt', 'rust-version.txt', 'c-version.txt', 'linker-version.txt', 'build.log',
    'c-layout.log', 'rust-c.log', 'c-rust.log', 'repeat-hashes.txt', 'repeat.log', 'elf-header.txt',
    'symbols.txt', 'c-symbols.txt', 'dependencies.txt', 'hashes.sha256', checks.MANIFEST,
]
# File -> text that it must contain.
MARKERS = {
    'rust-c.log': 'PASS rust-c layout buffers region',
    'c-rust.log': 'PASS c-rust layout buffers region',
    'repeat.log': 'PASS repeat-build hashes',
    'c-layout.log': 'size=24 align=8 address=0 length=8 flags=16 reserved=20',
    'rust-version.txt': 'rustc 1.101.0',
    'elf-header.txt': 'ELF64',
}
# 5 build commands for each of the 2 builds, and 3 test programs.
COMMAND_COUNT = 13
OUTPUT_COUNT = 5


def check_repeat_hashes(folder):
    lines = checks.read(folder, 'repeat-hashes.txt').splitlines()
    if len(lines) != OUTPUT_COUNT:
        raise checks.EvidenceError('repeat hash count')
    for line in lines:
        fields = line.split()
        if len(fields) != 3 or fields[1] != fields[2]:
            raise checks.EvidenceError('repeat hashes')


def validate(folder):
    for name in REQUIRED:
        checks.check_present(folder, name)
    for name, marker in MARKERS.items():
        checks.check_marker(folder, name, marker)
    if not re.search(r'system linker: \S.*\d', checks.read(folder, 'linker-version.txt')):
        raise checks.EvidenceError('linker version')
    checks.check_exit_codes(folder, COMMAND_COUNT)
    checks.check_symbols(folder, 'c-symbols.txt', ['abi002_add', 'abi002_sum_buffer', 'abi002_region_validate'])
    checks.check_symbols(folder, 'symbols.txt', ['abi002_rust_add', 'abi002_rust_sum', 'abi002_rust_region'])
    # The 2 programs must each use the C library.
    if checks.read(folder, 'dependencies.txt').count('[libc.so.6]') != 2:
        raise checks.EvidenceError('runtime dependencies')
    checks.check_hashes(folder, 'hashes.sha256')
    checks.check_manifest(folder)
    check_repeat_hashes(folder)


if __name__ == '__main__':
    checks.run_validation(validate, 'PASS qualification evidence validation')
