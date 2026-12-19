param([Parameter(Mandatory=$true)][string]$Tag)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
git rev-parse --verify "refs/tags/$Tag" | Out-Null
git checkout $Tag -- assets/pilot/manifest.json canon/
Write-Host "[GERI SARILDI] -> $Tag"
