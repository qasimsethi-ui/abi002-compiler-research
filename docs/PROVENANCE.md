# Evidence provenance

The workflow stores `identity.txt`, commit SHA, compiler versions, binaries, test logs, ELF header, symbol inventory, and hash manifest. These are evidence of execution, but a hash manifest stored alongside files is not an independent signature.

The current workflow does **not** assert a signed attestation. GitHub's `actions/attest@v4` can be added as a separate gated step if the repository plan permits it, using `id-token: write` and `attestations: write` permissions and `subject-path` targeting a built binary. For a signed artifact, verify with `gh attestation verify PATH --repo qasimsethi-ui/abi002-compiler-research` and check signer identity. If the repository is private and lacks attestation eligibility, mark provenance BLOCKED; do not claim PASS.

The tests deliberately avoid invalid non-null pointers; they cannot prove general memory safety or safe foreign pointer retention. Only the documented caller-owned borrowed-buffer contract is exercised.
