#!/usr/bin/env python3
import hashlib, pathlib, re, sys
p=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'evidence')
MANIFEST='evidence-manifest.sha256'
required=['identity.txt','commit.txt','rust-version.txt','c-version.txt','linker-version.txt','build.log','c-layout.log','rust-c.log','c-rust.log','repeat-hashes.txt','repeat.log','elf-header.txt','symbols.txt','c-symbols.txt','dependencies.txt','hashes.sha256',MANIFEST]
for f in required:
    path=p/f
    if not path.is_file() or not path.stat().st_size: raise SystemExit(f'FAIL missing/empty: {f}')
for f, marker in [('rust-c.log','PASS rust-c layout buffers region'),('c-rust.log','PASS c-rust layout buffers region'),('repeat.log','PASS repeat-build hashes'),('c-layout.log','size=24 align=8 address=0 length=8 flags=16 reserved=20')]:
    if marker not in (p/f).read_text(): raise SystemExit(f'FAIL marker: {f}')
if not re.search(r'rustc 1\.101\.0', (p/'rust-version.txt').read_text()): raise SystemExit('FAIL Rust pin')
if not re.search(r'system linker: \S.*\d', (p/'linker-version.txt').read_text()): raise SystemExit('FAIL linker version')
if 'ELF64' not in (p/'elf-header.txt').read_text(): raise SystemExit('FAIL ELF64')
# 5 build commands for each of the 2 builds, and 3 test programs.
exits=re.findall(r'^exit=(\d+)$', (p/'build.log').read_text(), re.M)
if exits!=['0']*13: raise SystemExit(f'FAIL build.log exit codes: {exits}')
for f, names in [('c-symbols.txt',('abi002_add','abi002_sum_buffer','abi002_region_validate')),('symbols.txt',('abi002_rust_add','abi002_rust_sum','abi002_rust_region'))]:
    text=(p/f).read_text()
    for name in names:
        if not re.search(rf'^[0-9a-f]+ T {name}$', text, re.M): raise SystemExit(f'FAIL symbol {name}: {f}')
if (p/'dependencies.txt').read_text().count('[libc.so.6]')!=2: raise SystemExit('FAIL runtime dependencies')
def check_manifest(name):
    listed=set()
    for line in (p/name).read_text().splitlines():
        m=re.fullmatch(r'([0-9a-f]{64})\s+(.+)',line)
        if not m: raise SystemExit(f'FAIL manifest syntax: {name}')
        rel=m.group(2).removeprefix('evidence/')
        file=p/rel
        if not file.is_file() or hashlib.sha256(file.read_bytes()).hexdigest()!=m.group(1): raise SystemExit(f'FAIL hash: {file}')
        listed.add(rel)
    return listed
check_manifest('hashes.sha256')
present={f.relative_to(p).as_posix() for f in p.rglob('*') if f.is_file()}-{MANIFEST}
if check_manifest(MANIFEST)!=present: raise SystemExit('FAIL evidence manifest does not list every file')
repeat=(p/'repeat-hashes.txt').read_text().splitlines()
if len(repeat)!=5: raise SystemExit('FAIL repeat hash count')
for line in repeat:
    bits=line.split()
    if len(bits)!=3 or bits[1]!=bits[2]: raise SystemExit('FAIL repeat hashes')
print('PASS qualification evidence validation')
