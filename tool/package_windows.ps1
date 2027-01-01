# Empaqueta AvanzarFIT para Windows en un .zip listo para descomprimir y usar.
#
# Uso, en PowerShell desde la carpeta del proyecto:
#   powershell -ExecutionPolicy Bypass -File tool\package_windows.ps1
#
# Resultado: dist\AvanzarFIT-<versión>-windows-x64.zip
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)').Matches[0].Groups[1].Value
flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación' }

$release = Join-Path $root 'build\windows\x64\runner\Release'
$stage = Join-Path $root "build\package\AvanzarFIT"
$dist = Join-Path $root 'dist'
$zip = Join-Path $dist "AvanzarFIT-$version-windows-x64.zip"

if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage, $dist | Out-Null
Copy-Item -Recurse "$release\*" $stage
if (Test-Path $zip) { Remove-Item -Force $zip }
Compress-Archive -Path $stage -DestinationPath $zip
Write-Host ">> Listo: $zip"
