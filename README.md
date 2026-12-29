# ABI-002 Qualification Extension (v14)

This is a standalone ADD-ON to the existing `abi002-compiler-research` repository. It does not replace the successful `abi-research.yml` smoke workflow.

## Scope
- C/Rust structure layout (size, alignment, offsets)
- C/Rust buffer exchange, null and empty input, overflow and output ownership contract
- Two isolated builds with SHA-256 comparison
- Hosted evidence, source SHA, logs and reviewer checklist
- Optional attestation generation (only if eligible); provenance verification remains a separate gate

## Install (PowerShell 7)
Extract ZIP. From the repository root, copy the package contents (excluding this README if preferred) into the repository. Then commit and push. The new workflow `.github/workflows/abi002-qualification.yml` can be triggered with `gh workflow run abi002-qualification.yml --ref main`.

Do not commit downloaded `ci-evidence` or binary results. All test artefacts are produced by CI.

## Gate status
All new tests are NOT RUN until a hosted workflow succeeds. A successful workflow qualifies the tested layout/buffer cases and repeat-build byte comparison, not arbitrary FFI memory safety. ABI-002 release remains HOLD pending provenance and independent sign-off.
