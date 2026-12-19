param([string]$GlbPath="")
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
foreach ($f in @('canon/ids.json','canon/decisions.json','assets/pilot/manifest.json')) { Get-Content $f -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null; Write-Host "[OK] $f" }
if ($GlbPath -and (Test-Path $GlbPath)) { Write-Host "SHA256: $( (Get-FileHash $GlbPath -Algorithm SHA256).Hash.ToLower() )" }
python scripts/check_canon.py
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
python scripts/check_pilot_gate.py
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
