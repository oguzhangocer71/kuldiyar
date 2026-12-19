[CmdletBinding()]
param(
    [string]$GlbPath = "",
    [double]$MeasuredFps = 60.0,
    [string]$RepoUrl = "",
    [switch]$Push,
    [string]$TagName = "",
    [string]$CommitMessage = "chore(auto): full autonomous verification and seal for stages 1-20"
)
$ErrorActionPreference = "Stop"
$root = (Get-Location).Path
$utf8 = New-Object System.Text.UTF8Encoding($false)

$pipe = Join-Path $root "scripts\kuldiyar_autonomous_pipeline.ps1"
if (-not (Test-Path -LiteralPath $pipe)) { throw "Eksik: scripts\kuldiyar_autonomous_pipeline.ps1" }

$argsList = @("-ExecutionPolicy", "Bypass", "-File", $pipe, "-AutoSealStage6", "-MeasuredFps", $MeasuredFps, "-Commit", "-CommitMessage", $CommitMessage)
if (-not [string]::IsNullOrWhiteSpace($GlbPath)) { $argsList += @("-GlbPath", $GlbPath) }
if (-not [string]::IsNullOrWhiteSpace($RepoUrl)) { $argsList += @("-RepoUrl", $RepoUrl) }
if ($Push) { $argsList += "-Push" }

& powershell @argsList

# SHA-256 butunluk dogrulamasi
$manJson = Join-Path $root "artifacts\pipeline_manifest.json"
$manSha  = Join-Path $root "artifacts\pipeline_manifest.sha256"
if ((Test-Path -LiteralPath $manJson) -and (Test-Path -LiteralPath $manSha)) {
    $expected = ((Get-Content -LiteralPath $manSha -Raw).Trim() -split "\s+")[0].ToLowerInvariant()
    $actual   = (Get-FileHash -LiteralPath $manJson -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expected -ne $actual) { throw "SHA-256 uyusmazligi: $actual != $expected" }
    Write-Host "[OK] pipeline_manifest.sha256 dogrulandi: $actual" -ForegroundColor Green
}

# Opsiyonel surum etiketi
if (-not [string]::IsNullOrWhiteSpace($TagName)) {
    git tag -f $TagName
    if ($Push) {
        $branch = (git rev-parse --abbrev-ref HEAD).Trim()
        git push -u origin $branch --tags
    }
}

git log -n 3 --oneline
git status --short
