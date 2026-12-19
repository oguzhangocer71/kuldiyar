[CmdletBinding()]
param(
    [string]$GlbPath = "",
    [string]$RepoUrl = "",
    [double]$MeasuredFps = 60.0,
    [switch]$ApproveGlb,
    [switch]$CommitAndPush,
    [string]$CommitMessage = "chore(stage6): consolidated audit and updates"
)
$ErrorActionPreference = "Stop"
$root = (Get-Location).Path

function Count-LockedDecisions {
    $decFile = Join-Path $root "canon\decisions.json"
    if (-not (Test-Path -LiteralPath $decFile)) { return 0 }
    if (Get-Command python -ErrorAction SilentlyContinue) {
        $pyCode = "import json,sys; d=json.load(open(sys.argv[1],encoding='utf-8')); c=lambda x:(1 if isinstance(x,dict) and x.get('locked') is True else 0)+(sum(c(v) for v in x.values()) if isinstance(x,dict) else sum(c(i) for i in x) if isinstance(x,list) else 0); print(c(d))"
        $out = & python -c $pyCode $decFile 2>$null
        if ($LASTEXITCODE -eq 0 -and ($out -match "^[0-9]+$")) { return [int]$out }
    }
    return 0
}

Write-Host "=== 1. DOSYA VE BETIK KONTROLU ===" -ForegroundColor Cyan
$req = @("canon\ids.json","canon\decisions.json","assets\pilot\manifest.json","scripts\verify_stage6.ps1","scripts\approve_stage6.ps1","scripts\rollback_stage6.ps1","godot\stage6_test.gd","godot\README.md",".github\workflows\stage6.yml")
foreach ($r in $req) { Write-Host (("{0} : {1}" -f $(if(Test-Path (Join-Path $root $r)){"OK"}else{"MISS"}), $r)) }

Write-Host "=== 2. GODOT TAB & LOG KONTROLU ===" -ForegroundColor Cyan
$gdRaw = [System.IO.File]::ReadAllText((Join-Path $root "godot\stage6_test.gd"))
$gdLines = $gdRaw -split "`r?`n"
$badSpace = @($gdLines | Where-Object { $_ -match "^ +[^ \t]" }).Count
$hasTab = ($gdRaw -match "`t")
Write-Host ("Satir={0} | TabVar={1} | BoslukGirinti={2} | EXPR={3} | FPS={4}" -f $gdLines.Count, $hasTab, $badSpace, ($gdRaw -match "\[STAGE6_EXPR\]"), ($gdRaw -match "\[STAGE6_FPS\]"))

Write-Host "=== 3. KANON, KARAR VE KAPI OZETI ===" -ForegroundColor Cyan
$ids = Get-Content (Join-Path $root "canon\ids.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$man = Get-Content (Join-Path $root "assets\pilot\manifest.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$locked = Count-LockedDecisions
$gates = @($man.gates.PSObject.Properties)
$open = @($gates | Where-Object { -not [bool]$_.Value }).Count
$gates | Select-Object @{N="Gate";E={$_.Name}}, @{N="Passed";E={[bool]$_.Value}} | Format-Table -AutoSize
Write-Host ("Stage={0} Status={1} OpenGates={2}/{3} IDs={4} Locked={5}" -f $man.stage, $man.status, $open, $gates.Count, $ids.ids.Count, $locked)

Write-Host "=== 4. PYTHON DOGULAYICILAR ===" -ForegroundColor Cyan
if (Get-Command python -ErrorAction SilentlyContinue) {
    foreach ($py in @("scripts\check_canon.py","scripts\check_pilot_gate.py")) {
        $p = Join-Path $root $py
        if (Test-Path $p) { & python $p }
    }
}

Write-Host "=== 5. STAGE 6 KAPILAR / GLB ONAY ===" -ForegroundColor Cyan
if ($ApproveGlb) {
    if ([string]::IsNullOrWhiteSpace($GlbPath) -or -not (Test-Path $GlbPath)) { throw "Gecerli -GlbPath gerekli." }
    Write-Host ("GLB SHA256: " + (Get-FileHash $GlbPath -Algorithm SHA256).Hash)
    & (Join-Path $root "scripts\approve_stage6.ps1") -GlbPath $GlbPath -MeasuredFps $MeasuredFps -MeshClean -ClothClean -Faces3x -LightingAndFps -SetApproved
} else {
    & (Join-Path $root "scripts\verify_stage6.ps1")
}

Write-Host "=== 6. GIT, REMOTE, AUTH & OPSIYONEL PUSH ===" -ForegroundColor Cyan
$branch = (git rev-parse --abbrev-ref HEAD).Trim()
git remote -v
if (Get-Command gh -ErrorAction SilentlyContinue) { gh auth status 2>&1 | Select-Object -First 4 }
if (-not [string]::IsNullOrWhiteSpace($RepoUrl)) {
    $null = git remote get-url origin 2>$null
    if ($LASTEXITCODE -ne 0) { git remote add origin $RepoUrl } else { git remote set-url origin $RepoUrl }
}
if ($CommitAndPush) {
    git add -A
    if (@(git status --porcelain).Count -gt 0) { git commit -m $CommitMessage }
    $hasOrigin = (git remote get-url origin 2>$null)
    if (-not [string]::IsNullOrWhiteSpace($hasOrigin)) { git push -u origin $branch --tags }
}
git log -n 5 --oneline
git status --short
