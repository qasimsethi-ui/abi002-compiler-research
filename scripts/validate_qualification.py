#!/usr/bin/env python3
import hashlib, pathlib, re, sys
p=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'evidence')
required=['identity.txt','commit.txt','rust-version.txt','c-version.txt','c-layout.log','rust-c.log','c-rust.log','repeat-hashes.txt','repeat.log','elf-header.txt','symbols.txt','hashes.sha256']
for f in required:
    path=p/f
    if not path.is_file() or not path.stat().st_size: raise SystemExit(f'FAIL missing/empty: {f}')
for f, marker in [('rust-c.log','PASS rust-c layout buffers region'),('c-rust.log','PASS c-rust layout buffers region'),('repeat.log','PASS repeat-build hashes')]:
    if marker not in (p/f).read_text(): raise SystemExit(f'FAIL marker: {f}')
if not re.search(r'rustc 1\.101\.0', (p/'rust-version.txt').read_text()): raise SystemExit('FAIL Rust pin')
if 'ELF64' not in (p/'elf-header.txt').read_text(): raise SystemExit('FAIL ELF64')
for line in (p/'hashes.sha256').read_text().splitlines():
    m=re.fullmatch(r'([0-9a-f]{64})\s+(.+)',line)
    if not m: raise SystemExit('FAIL manifest syntax')
    file=p/m.group(2).removeprefix('evidence/')
    if not file.is_file() or hashlib.sha256(file.read_bytes()).hexdigest()!=m.group(1): raise SystemExit(f'FAIL hash: {file}')
for line in (p/'repeat-hashes.txt').read_text().splitlines():
    bits=line.split()
    if len(bits)!=3 or bits[1]!=bits[2]: raise SystemExit('FAIL repeat hashes')
print('PASS qualification evidence validation')
