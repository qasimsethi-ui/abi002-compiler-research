# ABI-002 CI research update

This is a standalone, minimal Rust/C ABI fixture and CI evidence workflow. It does **not** reproduce all tests from the earlier package, notably buffer and struct layout tests. Passing this smoke test is **not** full ABI-002 acceptance.

The workflow runs on GitHub Actions and uploads evidence for 90 days. Optional attestation is controlled by repository variable `ENABLE_ATTESTATIONS`. GitHub Free/Pro/Team private repositories cannot use artifact attestations; Enterprise Cloud private repositories and eligible public repositories can.

Files: `.github/workflows/abi-research.yml`, `scripts/preflight.ps1`, `scripts/validate_evidence.py`, `docs/TROUBLESHOOTING_CHECKLIST.md`, and `fixtures/`.

To deploy: clone your repository, copy these files to its root, run preflight after committing the files, push to main, and trigger via `gh workflow run abi-research.yml -R qasimsethi-ui/abi002-compiler-research --ref main`.

**Status:** local configuration only, no hosted run or attestation has been verified.
