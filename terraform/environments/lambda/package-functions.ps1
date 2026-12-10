param([string[]]$Functions = @('s3_object', 'sns_notification', 'scheduled_audit', 'kinesis_metadata'))

$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Build = Join-Path $Root 'build'
New-Item -ItemType Directory -Force -Path $Build | Out-Null
foreach ($Function in $Functions) {
    $Source = Join-Path $Root "src\$Function"
    $Handler = Join-Path $Source 'handler.py'
    if (-not (Test-Path $Handler)) { throw "No existe el handler $Handler" }
    $Archive = Join-Path $Build "$Function.zip"
    Compress-Archive -Path $Handler -DestinationPath $Archive -Force
    Write-Host "Paquete generado: $Archive"
}
