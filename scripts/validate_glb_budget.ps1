param(
    [string]$ModelsRoot = "$PSScriptRoot\..\assets\models"
)
if (-not (Test-Path -LiteralPath $ModelsRoot)) {
    Write-Host "[GLB] Klasor bulunamadi: $ModelsRoot" -ForegroundColor Yellow
    exit 0
}
$files = Get-ChildItem -Path $ModelsRoot -Recurse -File -Include *.glb,*.fbx -EA SilentlyContinue
if (-not $files) {
    Write-Host "[GLB] Henuz .glb/.fbx dosyasi yok." -ForegroundColor Yellow
    exit 0
}
$issues = 0
foreach ($f in $files) {
    $mb = [Math]::Round($f.Length / 1MB, 2)
    $rel = $f.FullName.Substring((Resolve-Path $ModelsRoot).Path.Length).TrimStart('\')
    $isZone = $rel -like "zones\*"
    $limitMb = if ($isZone) { 60 } else { 25 }
    $nameOk = $f.BaseName -match '^[a-z0-9_]+$'
    if ($mb -gt $limitMb) {
        Write-Host "[FAIL] Boyut limiti asildi ($mb MB > $limitMb MB): $rel" -ForegroundColor Red
        $issues++
    } elseif (-not $nameOk) {
        Write-Host "[WARN] Isimlendirme kurali (lowercase_snake_case): $rel" -ForegroundColor Yellow
        $issues++
    } else {
        Write-Host "[OK] $rel ($mb MB)" -ForegroundColor Green
    }
}
Write-Host "[GLB] Toplam dosya: $($files.Count) | Uyari/Hata: $issues" -ForegroundColor Cyan
