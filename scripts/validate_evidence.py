import pathlib,sys,re,hashlib
p=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'evidence')
required=['rust-version.txt','c-version.txt','rust-c.log','c-rust.log','elf-header.txt','symbols.txt','hashes.sha256','identity.txt','abi.o','rust_calls_c','librust_export.a','c_calls_rust']
errors=[]
for name in required:
 f=p/name
 if not f.is_file() or f.stat().st_size==0: errors.append('missing/empty: '+name)
if not errors:
 if 'PASS rust-to-c' not in (p/'rust-c.log').read_text(): errors.append('rust-to-c missing PASS')
 if 'PASS c-to-rust' not in (p/'c-rust.log').read_text(): errors.append('c-to-rust missing PASS')
 if '1.101.0' not in (p/'rust-version.txt').read_text(): errors.append('wrong rust version')
 identity=(p/'identity.txt').read_text()
 if not re.search(r'run_id=\d+',identity) or not re.search(r'commit=[0-9a-f]{40}',identity): errors.append('invalid CI identity')
 for line in (p/'hashes.sha256').read_text().splitlines():
  m=re.fullmatch(r'([0-9a-f]{64})\s+(.+)',line)
  if not m: errors.append('invalid hash line');continue
  f=pathlib.Path(m.group(2))
  if not f.is_file() or hashlib.sha256(f.read_bytes()).hexdigest()!=m.group(1):errors.append('hash mismatch '+str(f))
print('PASS evidence validation' if not errors else 'FAIL: '+ '; '.join(errors))
sys.exit(bool(errors))
