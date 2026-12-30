#!/usr/bin/env python3
"""Checks the Rattle/C evidence. Stops at the first problem."""
import evidence_checks as checks

SOURCE_COMMIT = '3237c1496bb7566637d2bacf51c67d8c984d4e56'
# File -> text that it must contain. An empty text means that the file must only be present and not empty.
MARKERS = {
    'identity.txt': 'run_id=',
    'c-version.txt': 'gcc',
    'linker-version.txt': 'GNU ld',
    'rattle-source-revision.txt': SOURCE_COMMIT,
    'rattle-compiler.sha256': '',
    'rattle-c.log': 'PASS rattle-c layout buffers region',
    'c-rattle.log': 'PASS c-rattle layout buffers region',
    'elf-header.txt': 'ELF64',
    'dependencies.txt': '== abi002_calls_c',
    'build.log': '+ bazel build',
    checks.MANIFEST: '',
}
# 1 build command and 2 tests.
COMMAND_COUNT = 3


def validate(folder):
    for name, marker in MARKERS.items():
        checks.check_present(folder, name)
        checks.check_marker(folder, name, marker)
    checks.check_exit_codes(folder, COMMAND_COUNT)
    checks.check_manifest(folder)


if __name__ == '__main__':
    checks.run_validation(validate, 'PASS Rattle/C evidence validation')
