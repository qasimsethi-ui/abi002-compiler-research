"""Shared checks for the validate_*.py scripts. Each check raises EvidenceError at the first problem."""
import hashlib
import pathlib
import re
import sys

MANIFEST = 'evidence-manifest.sha256'


class EvidenceError(Exception):
    """The evidence does not meet a check."""


def evidence_folder():
    """Return the folder from the command line. The default is `evidence`."""
    return pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'evidence')


def read(folder, name):
    return (folder / name).read_text(errors='replace')


def check_present(folder, name):
    path = folder / name
    if not path.is_file() or not path.stat().st_size:
        raise EvidenceError(f'missing/empty: {name}')


def check_marker(folder, name, marker):
    if marker not in read(folder, name):
        raise EvidenceError(f'marker: {name}')


def check_exit_codes(folder, count):
    """Check that build.log records `count` commands, and that each one has exit code 0."""
    exits = re.findall(r'^exit=(\d+)$', read(folder, 'build.log'), re.M)
    if exits != ['0'] * count:
        raise EvidenceError(f'build.log exit codes: {exits}')


def check_symbols(folder, name, symbols):
    """Check that the `nm -g` report defines each function."""
    text = read(folder, name)
    for symbol in symbols:
        if not re.search(rf'^[0-9a-f]+ T {symbol}$', text, re.M):
            raise EvidenceError(f'symbol {symbol}: {name}')


def check_hashes(folder, name):
    """Check each hash in a sha256sum file. Return the names of the files that it lists."""
    listed = set()
    for line in read(folder, name).splitlines():
        match = re.fullmatch(r'([0-9a-f]{64})\s+(.+)', line)
        if not match:
            raise EvidenceError(f'manifest syntax: {name}')
        relative = match.group(2).removeprefix('evidence/')
        path = folder / relative
        if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != match.group(1):
            raise EvidenceError(f'hash: {relative}')
        listed.add(relative)
    return listed


def check_manifest(folder):
    """Check the hashes in the evidence manifest, and check that it lists every file."""
    present = {path.relative_to(folder).as_posix() for path in folder.rglob('*') if path.is_file()}
    if check_hashes(folder, MANIFEST) != present - {MANIFEST}:
        raise EvidenceError('evidence manifest does not list every file')


def run_validation(validate, success):
    """Run `validate` on the evidence folder. Print the result and set the exit code."""
    try:
        validate(evidence_folder())
    except EvidenceError as error:
        raise SystemExit(f'FAIL {error}')
    print(success)
