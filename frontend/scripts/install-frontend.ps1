$ErrorActionPreference = 'Stop'
$FrontendRoot = Split-Path $PSScriptRoot -Parent
Push-Location $FrontendRoot
try {
    npm ci
    if ($LASTEXITCODE -ne 0) { throw 'npm ci terminó con error.' }
} finally {
    Pop-Location
}
