#!/usr/bin/env python3
"""Checks the Rattle/C evidence. Stops at the first problem."""
import hashlib, pathlib, re, sys
p = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'evidence')
MANIFEST = 'evidence-manifest.sha256'
# File -> text that it must contain.
markers = {
    'identity.txt': 'run_id=', 'c-version.txt': 'gcc', 'linker-version.txt': 'GNU ld',
    'rattle-source-revision.txt': '3237c1496bb7566637d2bacf51c67d8c984d4e56', 'rattle-compiler.sha256': '',
    'rattle-c.log': 'PASS rattle-c layout buffers region', 'c-rattle.log': 'PASS c-rattle layout buffers region',
    'elf-header.txt': 'ELF64', 'dependencies.txt': '== abi002_calls_c', 'build.log': '+ bazel build', MANIFEST: '',
}
def fail(why): raise SystemExit('FAIL ' + why)
for name, marker in markers.items():
    f = p / name
    if not f.is_file() or not f.stat().st_size: fail(f'missing/empty: {name}')
    if marker not in f.read_text(errors='replace'): fail(f'marker: {name}')
# 1 build command and 2 tests.
exits = re.findall(r'^exit=(\d+)$', (p / 'build.log').read_text(errors='replace'), re.M)
if exits != ['0'] * 3: fail(f'build.log exit codes: {exits}')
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
print('PASS Rattle/C evidence validation')
