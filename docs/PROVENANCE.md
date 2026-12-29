# Evidence provenance

The workflow stores `identity.txt`, commit SHA, compiler versions, binaries, test logs, ELF header, symbol inventory, and hash manifest. These are evidence of execution, but a hash manifest stored alongside files is not an independent signature.

## Signed attestations

Both workflows use `actions/attest@v4` to make signed attestations when the repository variable `ENABLE_ATTESTATIONS` is `true`:

- `abi002-qualification.yml` attests each file in `evidence/a/`, including `rust_calls_c`.
- `abi-research.yml` attests its hash manifest, `evidence/hashes.sha256`, and the four binaries that the manifest lists. Run 52477274127 attested only the manifest. Run [52477830003](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52477830003) was the first to attest the binaries too.

To verify a qualification binary and its signer identity:

```powershell
gh attestation verify PATH --repo qasimsethi-ui/abi002-compiler-research --signer-workflow qasimsethi-ui/abi002-compiler-research/.github/workflows/abi002-qualification.yml
```

Verification passes only if the command exits with code 0. If the repository becomes private and lacks attestation eligibility, mark provenance BLOCKED; do not claim PASS.

## Verified run

On 2026-12-29, all five files in `evidence/a/` from qualification run [52476979402](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52476979402) passed this verification.

- Source commit: `291c555bb12888cd46c0ad07e70524e5e1400583`
- `rust_calls_c` SHA-256: `9b58efaeacd9d1e296e9a78bea683b3bbd509c575864ca475cb4f010a37c9c87`

Runs before 52476979402 did not make attestations. An attestation shows where and how a file was built. It does not show that the code is safe.

## Test limits

The tests deliberately avoid invalid non-null pointers; they cannot prove general memory safety or safe foreign pointer retention. Only the documented caller-owned borrowed-buffer contract is exercised.
