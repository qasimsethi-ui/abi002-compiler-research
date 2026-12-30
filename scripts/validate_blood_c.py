#!/usr/bin/env python3
"""Checks the Blood/C evidence. Stops at the first problem."""
import evidence_checks as checks

ARCHIVE_SHA256 = '0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84'
SOURCE_COMMIT = '427981f4d5a53da52eaa1f70b75170bd23c2de46'
# File -> text that it must contain. An empty text means that the file must only be present and not empty.
MARKERS = {
    'identity.txt': 'run_id=',
    'c-version.txt': 'clang version',
    'linker-version.txt': 'GNU ld',
    'blood-version.txt': '0.0.25',
    'blood-archive.sha256': ARCHIVE_SHA256,
    'blood-release-verify.txt': 'Verification succeeded',
    'blood-source-revision.txt': SOURCE_COMMIT,
    'blood-c-test.log': '',
    'blood-c.log': 'PASS blood-c layout buffers region',
    'c-blood.log': 'PASS c-blood layout buffers region',
    'smoke-test.log': '',
    'smoke-run.log': 'mean 5.0, with 1 of 3 above it',
    'elf-header.txt': 'ELF64',
    'dependencies.txt': '[libc.so.6]',
    'build.log': '+ ',
    'symbols.txt': '',
    checks.MANIFEST: '',
}
# 2 checks, 3 build commands and 5 tests.
COMMAND_COUNT = 10


def validate(folder):
    for name, marker in MARKERS.items():
        checks.check_present(folder, name)
        checks.check_marker(folder, name, marker)
    checks.check_exit_codes(folder, COMMAND_COUNT)
    checks.check_symbols(folder, 'symbols.txt', ['abi_blood_add', 'abi_blood_sum', 'abi_blood_region', 'abi_blood_probe'])
    checks.check_manifest(folder)


if __name__ == '__main__':
    checks.run_validation(validate, 'PASS Blood/C evidence validation')
