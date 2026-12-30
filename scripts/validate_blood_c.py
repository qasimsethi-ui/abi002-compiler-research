#!/usr/bin/env python3
"""Checks the Blood/C evidence. Stops at the first problem."""
import hashlib, pathlib, re, sys
p = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'evidence')
MANIFEST = 'evidence-manifest.sha256'
SHA = '0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84'
COMMIT = '427981f4d5a53da52eaa1f70b75170bd23c2de46'
# File -> text that it must contain.
markers = {
    'identity.txt': 'run_id=', 'c-version.txt': 'clang version', 'linker-version.txt': 'GNU ld',
    'blood-version.txt': '0.0.25', 'blood-archive.sha256': SHA, 'blood-release-verify.txt': 'Verification succeeded',
    'blood-source-revision.txt': COMMIT, 'blood-c-test.log': '', 'blood-c.log': 'PASS blood-c layout buffers region',
    'c-blood.log': 'PASS c-blood layout buffers region', 'smoke-test.log': '', 'smoke-run.log': 'mean 5.0, with 1 of 3 above it',
    'elf-header.txt': 'ELF64', 'dependencies.txt': '[libc.so.6]', 'build.log': '+ ', 'symbols.txt': '', MANIFEST: '',
}
def fail(why): raise SystemExit('FAIL ' + why)
for name, marker in markers.items():
    f = p / name
    if not f.is_file() or not f.stat().st_size: fail(f'missing/empty: {name}')
    if marker not in f.read_text(errors='replace'): fail(f'marker: {name}')
# 2 checks, 3 build commands and 5 tests.
exits = re.findall(r'^exit=(\d+)$', (p / 'build.log').read_text(errors='replace'), re.M)
if exits != ['0'] * 10: fail(f'build.log exit codes: {exits}')
symbols = (p / 'symbols.txt').read_text()
for name in ('abi_blood_add', 'abi_blood_sum', 'abi_blood_region', 'abi_blood_probe'):
    if not re.search(rf'^[0-9a-f]+ T {name}$', symbols, re.M): fail(f'symbol: {name}')
listed = set()
for line in (p / MANIFEST).read_text().splitlines():
    m = re.fullmatch(r'([0-9a-f]{64})\s+(.+)', line)
    if not m: fail('manifest syntax')
    rel = m.group(2).removeprefix('evidence/')
    f = p / rel
    if not f.is_file() or hashlib.sha256(f.read_bytes()).hexdigest() != m.group(1): fail(f'hash: {rel}')
    listed.add(rel)
if listed != {f.relative_to(p).as_posix() for f in p.rglob('*') if f.is_file()} - {MANIFEST}:
    fail('evidence manifest does not list every file')
print('PASS Blood/C evidence validation')
