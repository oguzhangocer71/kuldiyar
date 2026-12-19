param(
    [int]$MaxIterations = 2,
    [string]$Goal = "Stage 6 gate check and canon consistency fix",
    [string]$AgentExe = "",
    [string[]]$AgentArgs = @(),
    [string]$BaseTag = "stage6-base",
    [switch]$AutoCommit,
    [switch]$DryRunAgent
)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not (Test-Path ".git")) { throw ".git bulunamadi. Once git init + stage6-base al." }
if (-not (git show-ref --verify --quiet "refs/tags/$BaseTag")) { git tag -f $BaseTag | Out-Null }

for ($i = 1; $i -le $MaxIterations; $i++) {
    $cp = "auto-cp-$i"
    git tag -f $cp | Out-Null
    if (-not [string]::IsNullOrWhiteSpace($AgentExe)) {
        $cmdInfo = Get-Command $AgentExe -ErrorAction Stop
        $prompt = "$Goal | AGENTS.md oku, kapsam disina cikma."
        $finalArgs = @($AgentArgs) + @($prompt)
        if ($DryRunAgent) {
            Write-Host "[DRY-RUN] $($cmdInfo.Source) $($finalArgs -join ' ')"
        } else {
            & $cmdInfo.Source @finalArgs
            if ($LASTEXITCODE -ne 0) { git reset --hard $cp | Out-Null; continue }
        }
    }
    .\scripts\verify_stage6.ps1
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "[GERI SARMA] $cp noktasina donuluyor."
        git reset --hard $cp | Out-Null
        continue
    }
    if ($AutoCommit -and (git status --porcelain)) {
        git add -A
        git commit -m "chore(auto): pass stage-6 gates (iter $i)" | Out-Null
    }
    exit 0
}
exit 1