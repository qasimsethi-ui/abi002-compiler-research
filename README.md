# ABI-002 Qualification Extension (v14)

This repository contains Rust/C ABI fixtures and two CI evidence workflows:

- `.github/workflows/abi-research.yml`: the minimal smoke test. A pass is **not** full ABI-002 acceptance.
- `.github/workflows/abi002-qualification.yml`: the extended qualification tests. It does not replace the smoke test.

Each workflow uploads its evidence as an artifact and keeps it for 90 days.

## Scope
- C/Rust structure layout (size, alignment, offsets)
- C/Rust addition with wrapping, buffer exchange, null and empty input, and region validation
- Ownership and error contract (`docs/ABI002_CONTRACT.md`)
- Mandatory pass criteria (`docs/ABI002_PASS_CRITERIA.md`)
- Two isolated builds with SHA-256 comparison
- Hosted evidence, source SHA, logs and reviewer checklist
- Optional attestation generation (only if eligible); provenance verification remains a separate gate

## Run (PowerShell 7)
```powershell
gh workflow run abi-research.yml -R qasimsethi-ui/abi002-compiler-research --ref main
gh workflow run abi002-qualification.yml -R qasimsethi-ui/abi002-compiler-research --ref main
```

A push to `main` that changes the smoke-test fixtures, script or workflow also starts the smoke test. A push that changes the qualification fixtures, scripts or workflow starts the qualification tests. A push that changes only documents starts neither workflow.

Do not commit downloaded `ci-evidence` or binary results. All test artefacts are produced by CI.

## Attestation
The repository variable `ENABLE_ATTESTATIONS` controls the attestation step in both workflows. The step is skipped unless the value is `true`.

GitHub Free, Pro and Team plans support artifact attestations only in public repositories. Private repositories require GitHub Enterprise Cloud. Set the variable only if the repository is eligible.

## Gate status
- **Qualification tests:** PASS in hosted run [52479521955](https://github.com/qasimsethi-ui/abi002-compiler-research/actions/runs/52479521955).
- **Provenance:** attestations for the binaries from that run are verified. See `docs/PROVENANCE.md`.
- **Independent sign-off:** NOT COMPLETE. See `docs/REVIEWER_SIGNOFF.md`.

A successful workflow qualifies the tested layout/buffer cases and repeat-build byte comparison, not arbitrary FFI memory safety. ABI-002 release remains HOLD pending independent sign-off.
