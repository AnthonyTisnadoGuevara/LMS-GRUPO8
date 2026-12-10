param(
    [string]$ConfigPath,
    [string]$ApiUrl = '',
    [string]$ApiDocsUrl = ''
)

$ErrorActionPreference = 'Stop'
$FrontendRoot = Split-Path $PSScriptRoot -Parent
foreach ($EnvFile in @('.env', '.env.local', '.env.production', '.env.production.local')) {
    if (Test-Path (Join-Path $FrontendRoot $EnvFile)) { throw "La compilación se detiene porque existe $EnvFile. No se leerá ese archivo; use únicamente los parámetros públicos del script." }
}
if (-not [string]::IsNullOrWhiteSpace($ConfigPath)) {
    $Config = Get-Content -Raw -LiteralPath $ConfigPath | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($ApiUrl)) { $ApiUrl = [string]$Config.apiUrl }
    if ([string]::IsNullOrWhiteSpace($ApiDocsUrl)) { $ApiDocsUrl = [string]$Config.apiDocsUrl }
}
if ([string]::IsNullOrWhiteSpace($ApiUrl)) { throw 'ApiUrl es obligatorio para una compilación de producción.' }
try {
    $ParsedApiUrl = [uri]$ApiUrl
    if ($ParsedApiUrl.Scheme -ne 'https' -or $ParsedApiUrl.IsLoopback -or -not [string]::IsNullOrWhiteSpace($ParsedApiUrl.UserInfo) -or -not [string]::IsNullOrWhiteSpace($ParsedApiUrl.Query)) { throw 'ApiUrl debe ser HTTPS público, sin credenciales ni parámetros de consulta.' }
    if (-not [string]::IsNullOrWhiteSpace($ApiDocsUrl)) {
        $ParsedDocsUrl = [uri]$ApiDocsUrl
        if ($ParsedDocsUrl.Scheme -ne 'https' -or $ParsedDocsUrl.IsLoopback -or -not [string]::IsNullOrWhiteSpace($ParsedDocsUrl.UserInfo) -or -not [string]::IsNullOrWhiteSpace($ParsedDocsUrl.Query)) { throw 'ApiDocsUrl debe ser HTTPS público, sin credenciales ni parámetros de consulta.' }
    }
} catch { throw "Configuración de URL inválida: $_" }
$PreviousApiUrl = $env:VITE_API_URL
$PreviousDocsUrl = $env:VITE_API_DOCS_URL
try {
    $env:VITE_API_URL = $ApiUrl
    $env:VITE_API_DOCS_URL = $ApiDocsUrl
    Push-Location $FrontendRoot
    npm run build
    if ($LASTEXITCODE -ne 0) { throw 'La compilación de producción falló.' }
    $OutputRoot = Join-Path $FrontendRoot 'dist'
    if (-not (Test-Path (Join-Path $OutputRoot 'index.html'))) { throw 'La compilación no generó dist/index.html.' }
    if (Get-ChildItem $OutputRoot -Force -Recurse | Where-Object { $_.Name -like '.env*' }) { throw 'La salida contiene un archivo .env.' }
    Write-Host "Salida de producción validada: $OutputRoot"
} finally {
    Pop-Location -ErrorAction SilentlyContinue
    $env:VITE_API_URL = $PreviousApiUrl
    $env:VITE_API_DOCS_URL = $PreviousDocsUrl
}
