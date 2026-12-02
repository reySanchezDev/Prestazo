[CmdletBinding()]
param(
    [switch]$Clean
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$outputDirectory = Join-Path $projectRoot 'APK_QA'
$targetApk = Join-Path $outputDirectory 'prestazo.apk'
$keyProperties = Join-Path $projectRoot 'android\key.properties'
$flutterCommand = Get-Command flutter.bat -ErrorAction SilentlyContinue
if (-not $flutterCommand) {
    $flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
}

Write-Host 'Prestazo - APK QA release' -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'pubspec.yaml'))) {
    throw 'No se encontro pubspec.yaml. Ejecute el script desde el repositorio Prestazo.'
}
if (-not (Test-Path -LiteralPath $keyProperties)) {
    throw 'No existe android/key.properties. Configure primero la firma release autorizada.'
}
if (-not $flutterCommand) {
    throw 'No se encontro Flutter en PATH. Abra una terminal con Flutter configurado.'
}

function Invoke-Flutter {
    param([Parameter(Mandatory)][string[]]$Arguments)
    & $flutterCommand.Source @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter fallo con codigo ${LASTEXITCODE}: flutter $($Arguments -join ' ')"
    }
}

Push-Location $projectRoot
try {
    if ($Clean) {
        Write-Host '1/4 Limpiando compilaciones anteriores...'
        Invoke-Flutter @('clean')
    } else {
        Write-Host '1/3 Conservando caches de Flutter/Gradle (use -Clean si lo necesita)...'
    }

    $step = if ($Clean) { '2/4' } else { '2/3' }
    Write-Host "$step Generando APK release firmado..."
    Invoke-Flutter @('build', 'apk', '--release')

    $builtApk = Get-ChildItem -LiteralPath (Join-Path $projectRoot 'build\app\outputs') -Filter 'app-release.apk' -File -Recurse |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if (-not $builtApk) {
        throw 'Flutter termino correctamente, pero no se encontro app-release.apk en build/app/outputs.'
    }

    $step = if ($Clean) { '3/4' } else { '3/3' }
    Write-Host "$step Copiando APK a APK_QA\prestazo.apk..."
    New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null
    Copy-Item -LiteralPath $builtApk.FullName -Destination $targetApk -Force

    $sizeMb = [math]::Round((Get-Item -LiteralPath $targetApk).Length / 1MB, 2)
    Write-Host "APK listo: $targetApk ($sizeMb MB)" -ForegroundColor Green
} finally {
    Pop-Location
}
