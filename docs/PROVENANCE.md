# Evidence provenance

The workflow stores `identity.txt`, commit SHA, compiler and linker versions, build commands with exit codes, binaries, test logs, ELF header, symbol inventories, runtime dependencies, and hash manifests. These are evidence of execution, but a hash manifest stored alongside files is not an independent signature.

## Signed attestations

Both workflows use `actions/attest@v4` to make signed attestations when the repository variable `ENABLE_ATTESTATIONS` is `true`:

- `abi002-qualification.yml` attests each file in `evidence/a/`, including `rust_calls_c`, and `evidence/evidence-manifest.sha256`. That manifest lists the hash of every other evidence file.
- `abi-research.yml` attests its hash manifest, `evidence/hashes.sha256`, and the four binaries that the manifest lists. Run 52477274127 attested only the manifest. Run [52477830003](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52477830003) was the first to attest the binaries too.

To verify a qualification binary and its signer identity:

```powershell
gh attestation verify PATH --repo qasimsethi-ui/abi002-compiler-research --signer-workflow qasimsethi-ui/abi002-compiler-research/.github/workflows/abi002-qualification.yml
```

Verification passes only if the command exits with code 0. If the repository becomes private and lacks attestation eligibility, mark provenance BLOCKED; do not claim PASS.

## Verified run

On 2026-12-29, all five files in `evidence/a/` and the evidence manifest from qualification run [52479521955](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52479521955) passed this verification.

- Source commit: `7d9d4a6ed55f1c586feccc04b7c278c6b99999b0`
- `rust_calls_c` SHA-256: `df5106701b891079fd4af1593cf34ccf153e26a34e7fe10a7b9bc6de62703369`
- `evidence-manifest.sha256` SHA-256: `75d026ced5ad08ad548679472871d040812063a854270bd267d90a10ec4214ea`

Run [52476979402](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52476979402) also has verified attestations, but its evidence did not meet all the criteria in [ABI002_PASS_CRITERIA.md](ABI002_PASS_CRITERIA.md). Earlier qualification runs did not make attestations. An attestation shows where and how a file was built. It does not show that the code is safe.

## Test limits

The tests deliberately avoid invalid non-null pointers; they cannot prove general memory safety or safe foreign pointer retention. Only the documented caller-owned borrowed-buffer contract is exercised.
