param(
    [Parameter(Mandatory=$true)][string]$GlbPath,
    [double]$MeasuredFps = 0,
    [switch]$MeshClean,
    [switch]$ClothClean,
    [switch]$Faces3x,
    [switch]$LightingAndFps,
    [switch]$SetApproved
)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
if (-not (Test-Path $GlbPath)) { throw "GLB bulunamadi: $GlbPath" }
$root = (Get-Location).Path
$u = New-Object System.Text.UTF8Encoding($false)
$manPath = Join-Path $root "assets\pilot\manifest.json"
$man = Get-Content $manPath -Raw -Encoding UTF8 | ConvertFrom-Json
$sha = (Get-FileHash $GlbPath -Algorithm SHA256).Hash.ToLower()
$man.artifact.filename = (Split-Path $GlbPath -Leaf)
$man.artifact.sha256 = $sha
if ($MeshClean)      { $man.gates.mesh_clean = $true }
if ($ClothClean)     { $man.gates.cloth_knee_clipping_free = $true }
if ($Faces3x)        { $man.gates.facial_expressions_3x = $true }
if ($LightingAndFps) { $man.gates.lighting_and_fps_passed = $true }
if ($SetApproved)    { $man.status = "APPROVED" }
[IO.File]::WriteAllText($manPath, ($man | ConvertTo-Json -Depth 5), $u)
Write-Host "[GÜNCELLENDİ] SHA256: $sha | FPS: $MeasuredFps | Status: $($man.status)"
.\scripts\verify_stage6.ps1 -GlbPath $GlbPath