param([string]$QtBin = "", [string]$PopplerBin = "")
$ErrorActionPreference = "Stop"
$project = Resolve-Path (Join-Path $PSScriptRoot "../..")
Set-Location $project
cmake --build build --config Release
$exe = Join-Path $project "build/Release/md-office-converter.exe"
if (-not (Test-Path $exe)) { throw "找不到 $exe" }
if ($QtBin -eq "") { $QtBin = Split-Path (Get-Command windeployqt.exe -ErrorAction Stop).Source }
& (Join-Path $QtBin "windeployqt.exe") --release --qmldir (Join-Path $project "qml") --no-translations $exe
$tools = Join-Path $project "build/Release/tools"
New-Item -ItemType Directory -Force $tools | Out-Null
$poppler = Join-Path $project "tools/pdftotext.exe"
if ($PopplerBin -ne "") {
    $poppler = Join-Path $PopplerBin "pdftotext.exe"
    if (-not (Test-Path $poppler)) { throw "PopplerBin 中没有 pdftotext.exe" }
    Copy-Item $poppler $tools -Force
    Get-ChildItem $PopplerBin -Filter *.dll | Copy-Item -Destination (Split-Path $exe) -Force
} elseif (Test-Path $poppler) {
    Copy-Item $poppler $tools -Force
}
Write-Host "Portable Windows build: $exe"
