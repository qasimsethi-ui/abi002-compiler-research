#Requires -Version 7.0
[CmdletBinding()]
param([string]$Repo='qasimsethi-ui/abi002-compiler-research',[string]$Workflow='abi-research.yml')
$ErrorActionPreference='Stop'
$fail=0
function Check($Name,[scriptblock]$Test){
  try { & $Test; Write-Host "PASS: $Name" -ForegroundColor Green }
  catch { Write-Host "FAIL: $Name - $($_.Exception.Message)" -ForegroundColor Red; $script:fail++ }
}
Check 'Git installed' { if(-not (Get-Command git -ErrorAction SilentlyContinue)){throw 'Install Git'} }
Check 'GitHub CLI installed' { if(-not (Get-Command gh -ErrorAction SilentlyContinue)){throw 'Install gh'} }
Check 'GitHub CLI authenticated' { gh auth status 2>&1 | Out-Null; if($LASTEXITCODE -ne 0){throw 'Run gh auth login'} }
Check 'Repository reachable' { gh repo view $Repo --json nameWithOwner --jq '.nameWithOwner' | Out-Null; if($LASTEXITCODE -ne 0){throw 'No access'} }
Check 'Current branch and clean working tree' {
  if(-not (Test-Path .git)){throw 'Run inside cloned repository'}
  if((git branch --show-current).Trim() -ne 'main'){throw 'Switch to main'}
  if(git status --porcelain){throw 'Commit or stash changes first'}
}
Check 'Workflow file present' { if(-not (Test-Path ".github/workflows/$Workflow")){throw 'Workflow missing'} }
Check 'Fixture files present' { @('fixtures/abi.c','fixtures/rust_calls_c.rs','fixtures/rust_export.rs','fixtures/c_calls_rust.c','scripts/evidence_checks.py','scripts/validate_evidence.py') | ForEach-Object { if(-not (Test-Path $_)){throw "Missing $_"} } }
Check 'Actions access' { gh api "repos/$Repo/actions/permissions" --jq '.enabled' | Out-Null; if($LASTEXITCODE -ne 0){throw 'Cannot query Actions permissions'} }
Write-Host "Preflight failures: $fail"
if($fail -gt 0){exit 1}
Write-Host "Preflight passed. Deploy with git push, then: gh workflow run $Workflow -R $Repo --ref main"
