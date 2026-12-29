# Blood/C status

Blood/C is an independent gate. It does not block or qualify Rust/C ABI-002.

**Compiler:** Blood v0.0.25, commit `427981f4d5a53da52eaa1f70b75170bd23c2de46`
**Archive:** `blood-0.0.25-linux-x86_64.tar.gz`, SHA-256 `0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84`

| Gate | Status | Evidence |
|---|---|---|
| Release checksum | PASS on 2026-12-29 | `gh release verify-asset` verified the archive against the signed attestation of the immutable release v0.0.25. |
| Upstream C example (smoke test) | NOT_RUN | `smoke-test.log`, `smoke-run.log` |
| Blood calls C, shared contract | NOT_RUN | `blood-c.log`, `blood-c-test.log` |
| C calls Blood, shared contract | NOT_RUN | `c-blood.log` |

The shared contract is [ABI002_CONTRACT.md](ABI002_CONTRACT.md).

## Limits

- The release attestation shows that the archive is the one in the upstream release. It does not show how the archive was built. Upstream has no build provenance attestation for it.
- The release commit has no verified signature.
- Upstream calls Blood pre-alpha. A PASS applies only to v0.0.25 on Linux x86-64.
- The workflow does not attest its evidence, because its job runs a third-party compiler and must not have signing permission.
