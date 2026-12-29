# GitHub Actions troubleshooting checklist

## Before deployment
- [ ] Run `pwsh -File scripts/preflight.ps1` from the repository root.
- [ ] Confirm `.github/workflows/abi-research.yml` is committed to `main`.
- [ ] Confirm the four `fixtures/` files and validator are committed.
- [ ] Confirm `gh auth status` and `gh repo view qasimsethi-ui/abi002-compiler-research`.
- [ ] Check Actions is enabled and workflow permissions are appropriate.
- [ ] Set repository variable `ENABLE_ATTESTATIONS=true` **only if** the repository/plan supports attestations.

## Deployment and run
- [ ] `git add . && git commit -m "Add ABI-002 evidence workflow" && git push origin main`
- [ ] `gh workflow list -R qasimsethi-ui/abi002-compiler-research`
- [ ] `gh workflow run abi-research.yml -R qasimsethi-ui/abi002-compiler-research --ref main`
- [ ] `gh run list -R qasimsethi-ui/abi002-compiler-research --workflow abi-research.yml --limit 5`
- [ ] `gh run view RUN_ID -R qasimsethi-ui/abi002-compiler-research --log-failed`
- [ ] `gh run download RUN_ID -R qasimsethi-ui/abi002-compiler-research -n abi002-evidence -D evidence`
- [ ] Run `python3 scripts/validate_evidence.py evidence` from repository root.

## If something fails
- [ ] Workflow missing: check file path, default branch and `workflow_dispatch`.
- [ ] Upload denied: check credential workflow-file permission; try GitHub CLI with an authenticated account.
- [ ] Workflow disabled: enable it in Actions settings.
- [ ] Rust mismatch: inspect `rustc -vV`, toolchain installation logs.
- [ ] Link failure: inspect compiler and linker output, target architecture.
- [ ] No artifact: inspect failed job logs; upload step runs with `if: always()`.
- [ ] Attestation failure: check plan eligibility and `ENABLE_ATTESTATIONS`; private repository on non-Enterprise Cloud plan must leave it disabled.
- [ ] Hash failure: verify archive extraction path and ensure binaries have not been altered.
- [ ] Keep release decision HOLD until run ID, SHA, tests, evidence and reviewer sign-off are verified.
