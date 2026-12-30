#!/usr/bin/env python3
"""Checks the ABI-002 smoke-test evidence. Reports all the problems if every file is present."""
import re
import sys

import evidence_checks as checks

REQUIRED = [
    'rust-version.txt', 'c-version.txt', 'rust-c.log', 'c-rust.log', 'elf-header.txt', 'symbols.txt',
    'hashes.sha256', 'identity.txt', 'abi.o', 'rust_calls_c', 'librust_export.a', 'c_calls_rust',
]
# File -> text that it must contain.
MARKERS = {
    'rust-c.log': 'PASS rust-to-c',
    'c-rust.log': 'PASS c-to-rust',
    'rust-version.txt': '1.101.0',
}


def check_identity(folder):
    identity = checks.read(folder, 'identity.txt')
    if not re.search(r'run_id=\d+', identity) or not re.search(r'commit=[0-9a-f]{40}', identity):
        raise checks.EvidenceError('invalid CI identity')


def collect(calls):
    """Run each check. Return the problems."""
    problems = []
    for check, *arguments in calls:
        try:
            check(*arguments)
        except checks.EvidenceError as error:
            problems.append(str(error))
    return problems


def main():
    folder = checks.evidence_folder()
    problems = collect((checks.check_present, folder, name) for name in REQUIRED)
    if not problems:
        problems = collect([
            *((checks.check_marker, folder, name, marker) for name, marker in MARKERS.items()),
            (check_identity, folder),
            (checks.check_hashes, folder, 'hashes.sha256'),
        ])
    print('FAIL: ' + '; '.join(problems) if problems else 'PASS evidence validation')
    return bool(problems)


if __name__ == '__main__':
    sys.exit(main())
