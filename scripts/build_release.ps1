param(
    [string]$Product = "default",
    [string]$Version = "1.0.0"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$devEco = "D:\software\DevEco Studio"
$node = Join-Path $devEco "tools\node\node.exe"
$hvigor = Join-Path $devEco "tools\hvigor\hvigor\bin\hvigor.js"
$java = Join-Path $devEco "jbr\bin\java.exe"
$signTool = Join-Path $devEco "sdk\default\openharmony\toolchains\lib\hap-sign-tool.jar"

$env:DEVECO_SDK_HOME = Join-Path $devEco "sdk"
$env:JAVA_HOME = Join-Path $devEco "jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

Write-Host "Building release App Pack..." -ForegroundColor Cyan
& $node $hvigor --mode project -p "product=$Product" -p buildMode=release assembleApp --no-daemon

$app = Get-ChildItem "build\outputs\$Product\*-signed.app" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $app) {
    throw "App Pack was not generated. Check the release signing config and hvigor output."
}

Write-Host "Verifying signature profile..." -ForegroundColor Cyan
$inspect = Join-Path $root "build\signinspect"
New-Item -ItemType Directory -Force $inspect | Out-Null
$cert = Join-Path $inspect "release-cert.cer"
$profile = Join-Path $inspect "release-profile.p7b"
$profileJson = Join-Path $inspect "release-profile.json"

& $java -jar $signTool verify-app -inFile $app.FullName -outCertChain $cert -outProfile $profile
& $java -jar $signTool verify-profile -inFile $profile -outFile $profileJson

$result = Get-Content $profileJson -Raw | ConvertFrom-Json
$type = $result.content.type
if ($type -ne "release") {
    Write-Host ""
    Write-Host "BLOCKED: current signature profile type is '$type', not 'release'." -ForegroundColor Red
    Write-Host "Configure a release certificate and Release Profile before uploading." -ForegroundColor Yellow
    Write-Host "See docs\正式上架包说明.md for the exact steps." -ForegroundColor Yellow
    exit 1
}

$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
$target = Join-Path $dist "cidi-$Version-release.app"
Copy-Item $app.FullName $target -Force
$hash = Get-FileHash $target -Algorithm SHA256

Write-Host ""
Write-Host "Release App Pack ready:" -ForegroundColor Green
Write-Host "  $target"
Write-Host "  SHA256: $($hash.Hash)"
Write-Host "  Profile type: release"
