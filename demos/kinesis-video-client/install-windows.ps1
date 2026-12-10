param(
    [string]$GStreamerBin = 'C:\gstreamer\1.0\msvc_x86_64\bin',
    [switch]$InstallPrerequisites
)

$ErrorActionPreference = 'Stop'
$DemoRoot = $PSScriptRoot
$SdkRoot = Join-Path $DemoRoot 'vendor\amazon-kinesis-video-streams-producer-sdk-cpp'

if ($InstallPrerequisites) {
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        throw 'Instale Chocolatey desde su fuente oficial y vuelva a ejecutar este script.'
    }
    choco install git cmake pkgconfiglite m4 nasm strawberryperl --yes --no-progress
    choco install gstreamer --version=1.22.12 --yes --no-progress
    choco install gstreamer-devel --version=1.22.12 --yes --no-progress
}

foreach ($tool in @('git', 'cmake', 'nmake', 'pkg-config')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "No se encontró $tool. Ejecute desde una consola x64 de herramientas de Visual Studio."
    }
}
if (-not (Test-Path (Join-Path $GStreamerBin 'gst-inspect-1.0.exe'))) {
    throw "No se encontró GStreamer en $GStreamerBin. Instale GStreamer runtime y development 1.22.12."
}
$env:PATH = "$GStreamerBin;$env:PATH"
& (Join-Path $GStreamerBin 'gst-inspect-1.0.exe') kvssink *> $null
if ($LASTEXITCODE -eq 0) {
    Write-Host 'kvssink ya está disponible en GStreamer.'
}

if (-not (Test-Path $SdkRoot)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $SdkRoot) | Out-Null
    git clone --depth 1 --branch v3.6.0 https://github.com/awslabs/amazon-kinesis-video-streams-producer-sdk-cpp.git $SdkRoot
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo obtener el SDK oficial.' }
}
$BuildRoot = Join-Path $SdkRoot 'build'
New-Item -ItemType Directory -Force -Path $BuildRoot | Out-Null
Push-Location $BuildRoot
try {
    cmake -G 'NMake Makefiles' -DBUILD_GSTREAMER_PLUGIN=ON ..
    if ($LASTEXITCODE -ne 0) { throw 'Falló la configuración CMake.' }
    nmake
    if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación del Producer SDK.' }
} finally {
    Pop-Location
}
$env:GST_PLUGIN_PATH = $BuildRoot
& (Join-Path $GStreamerBin 'gst-inspect-1.0.exe') kvssink *> $null
if ($LASTEXITCODE -ne 0) { throw 'La compilación terminó, pero GStreamer no pudo cargar el plugin kvssink.' }
Write-Host "SDK compilado. Ejecute producer.py --help y configure GSTREAMER bin en PATH: $GStreamerBin"
