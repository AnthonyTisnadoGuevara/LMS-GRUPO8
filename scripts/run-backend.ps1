$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$envFile = Join-Path $projectRoot '.env'
if (-not (Test-Path -LiteralPath $envFile)) {
    throw 'Cree .env a partir de .env.example y configure las variables locales de PostgreSQL y JWT.'
}

foreach ($line in Get-Content -LiteralPath $envFile) {
    $entry = $line.Trim()
    if (-not $entry -or $entry.StartsWith('#')) { continue }
    $splitAt = $entry.IndexOf('=')
    if ($splitAt -lt 1) { continue }
    $name = $entry.Substring(0, $splitAt).Trim()
    $value = $entry.Substring($splitAt + 1).Trim()
    if ($value.Length -ge 2 -and (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'")))) {
        $value = $value.Substring(1, $value.Length - 2)
    }
    Set-Item -Path "Env:$name" -Value $value
}

$required = @('SUPABASE_DB_URL','SUPABASE_DB_USERNAME','SUPABASE_DB_PASSWORD','SUPABASE_MIGRATION_USERNAME','SUPABASE_MIGRATION_PASSWORD','JWT_SECRET')
$missing = @($required | Where-Object { -not (Get-Item -Path "Env:$_" -ErrorAction SilentlyContinue).Value })
if ($missing.Count -gt 0) {
    throw ('Configure estas variables en .env: ' + ($missing -join ', '))
}
$localPostgresUrlPattern = '(?i)^jdbc:postgresql://(?:localhost|127\.0\.0\.1|\[::1\])(?::\d+)?(?:/|[?;]|$)'
if ($env:SUPABASE_DB_URL -notmatch $localPostgresUrlPattern) {
    throw 'Inicio cancelado: este script de desarrollo solo permite PostgreSQL local (localhost, 127.0.0.1 o [::1]). Se bloquean las bases remotas, incluida Supabase, para impedir migraciones Flyway fuera del entorno local.'
}

Push-Location $projectRoot
try {
    & .\mvnw.cmd spring-boot:run
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
