[CmdletBinding()]
param(
    [string]$RepoUrl = "",
    [string]$GlbPath = "",
    [double]$MeasuredFps = 60.0,
    [switch]$DoPush
)
$ErrorActionPreference = "Stop"
$root = (Get-Location).Path
$approve = -not [string]::IsNullOrWhiteSpace($GlbPath)
& (Join-Path $root "scripts\stage6_all_in_one.ps1") -RepoUrl $RepoUrl -GlbPath $GlbPath -MeasuredFps $MeasuredFps -ApproveGlb:$approve
git add -A
if (@(git status --porcelain).Count -gt 0) {
    git commit -m "chore(stage6): repair audit script, add CI and finalize"
}
$origin = ""
try { $origin = (git remote get-url origin 2>$null).Trim() } catch { $origin = "" }
if ($DoPush -and -not [string]::IsNullOrWhiteSpace($origin)) {
    $branch = (git rev-parse --abbrev-ref HEAD).Trim()
    git push -u origin $branch --tags
} elseif ($DoPush) {
    Write-Warning "origin remote tanimli degil; push atlandi."
}
git log -n 5 --oneline
git status --short
