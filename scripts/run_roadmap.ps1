[CmdletBinding()]
param(
    [ValidateRange(1,20)][int]$TargetStage = 6,
    [switch]$InitOnly,
    [switch]$CommitChanges,
    [string]$CommitMessage = "feat(roadmap): add 1-20 stage plan and runner"
)
$ErrorActionPreference = "Stop"
$root = (Get-Location).Path
$planFile = Join-Path $root "roadmap\stages_1_to_20.json"
if (-not (Test-Path -LiteralPath $planFile)) { throw "Plan bulunamadi: $planFile" }
$plan = Get-Content -LiteralPath $planFile -Raw -Encoding UTF8 | ConvertFrom-Json

$md = @("# KULDIYAR - 1-20 Asama Yol Haritasi", "", "| Asama | Faz | Baslik | Kapi | Durum |", "| :---: | :--- | :--- | :--- | :--- |")
foreach ($s in $plan.stages) {
    $st = if ($s.stage -lt 6) { "DONE" } elseif ($s.stage -eq 6) { "GATE_HOLD" } elseif ($s.stage -le $TargetStage) { "ACTIVE" } else { "PLANNED" }
    $md += ("| {0} | {1} | {2} | `{3}` | {4} |" -f $s.stage, $s.phase, $s.title, $s.gate, $st)
}
[System.IO.File]::WriteAllText((Join-Path $root "roadmap\ROADMAP.md"), (($md -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))

if (-not $InitOnly) {
    if (Test-Path (Join-Path $root "scripts\stage6_finalize.ps1")) {
        & (Join-Path $root "scripts\stage6_finalize.ps1")
    }
    $stageDir = Join-Path $root ("stages\stage_{0:D2}" -f $TargetStage)
    New-Item -ItemType Directory -Path $stageDir -Force | Out-Null
    $meta = @{ stage = $TargetStage; generated_at = (Get-Date -Format "o"); head = (git rev-parse --short HEAD) } | ConvertTo-Json
    [System.IO.File]::WriteAllText((Join-Path $stageDir "brief.json"), ($meta + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
}

if ($CommitChanges) {
    git add -A
    if (@(git status --porcelain).Count -gt 0) { git commit -m $CommitMessage }
}
git log -n 3 --oneline
git status --short
