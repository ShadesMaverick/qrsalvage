# verify.ps1 – einziger Prüfbefehl dieses Projekts (Definition of Done).
#   ./verify.ps1          alle Checks (vor Commit/Merge)
#   ./verify.ps1 --fast   schnelle Checks; laufen nach jeder Agent-Runde automatisch (Harness, herdr Hub)
# Neue Prüfschritte hier ergänzen: Step 'Name' { befehl } [-Full = nur im vollen Lauf]
$ErrorActionPreference = 'Continue'
$Fast = ($args -contains '--fast') -or ($args -contains '-Fast')
Set-Location $PSScriptRoot
$failed = @()

function Step([string]$Name, [scriptblock]$Run, [switch]$Full) {
  if ($Full -and $Fast) { return }
  Write-Host "`n> $Name" -ForegroundColor Cyan
  $global:LASTEXITCODE = 0
  $ok = $true
  # A missing tool raises CommandNotFoundException and leaves LASTEXITCODE at 0: count it as failed.
  try { & $Run } catch { Write-Host $_ -ForegroundColor Red; $ok = $false }
  if (-not $ok -or $LASTEXITCODE -ne 0) {
    $script:failed += $Name
    Write-Host "x $Name" -ForegroundColor Red
  }
}

# Same tools and versions as requirements.txt / CI, in a throwaway uv env (the .venv stays untouched).
function Py { uv run --no-project --python 3.12 --with-requirements requirements.txt --with-editable . python @args }
Step 'ruff check' { Py -m ruff check . }
# mypy on 3.12 is the run that counts (AGENTS.md); seconds, so it belongs in every agent round.
Step 'mypy' { Py -m mypy }
Step 'ruff format' { Py -m ruff format --check . } -Full
# The test suite takes ~21 min serial here (regression ~4 min of it): too slow for the 10-minute
# check after each agent round, so only in the full run (before a commit, and in CI).
Step 'pytest (not regression)' { Py -m pytest -m 'not regression' -q } -Full
Step 'pytest (regression)' { Py -m pytest -m regression -q } -Full

# Security (full run only, same in CI): risky code patterns and dependencies with known vulnerabilities.
Step 'semgrep' { semgrep scan --config p/default --error --metrics off --quiet --disable-version-check } -Full
Step 'trivy' { trivy fs --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 --quiet --skip-dirs '**/.worktrees' --skip-dirs '.claude/worktrees' . } -Full

if ($failed) {
  Write-Host "`nROT: $($failed -join ', ')" -ForegroundColor Red
  exit 1
}
Write-Host "`nGRUEN$(if ($Fast) { ' (fast)' })" -ForegroundColor Green
exit 0
