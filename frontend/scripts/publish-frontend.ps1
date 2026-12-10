param(
    [string]$ConfigPath,
    [string]$BucketName = '',
    [string]$Region = '',
    [string]$Profile = '',
    [string]$DistributionId = '',
    [switch]$InvalidateCloudFront,
    [switch]$Execute
)

$ErrorActionPreference = 'Stop'
if (-not [string]::IsNullOrWhiteSpace($ConfigPath)) {
    $Config = Get-Content -Raw -LiteralPath $ConfigPath | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($BucketName)) { $BucketName = [string]$Config.bucketName }
    if ([string]::IsNullOrWhiteSpace($Region)) { $Region = [string]$Config.awsRegion }
    if ([string]::IsNullOrWhiteSpace($Profile)) { $Profile = [string]$Config.awsProfile }
    if ([string]::IsNullOrWhiteSpace($DistributionId)) { $DistributionId = [string]$Config.cloudFrontDistributionId }
}
if ([string]::IsNullOrWhiteSpace($Profile)) { $Profile = 'default' }
$FrontendRoot = Split-Path $PSScriptRoot -Parent
$DistRoot = Join-Path $FrontendRoot 'dist'
if (-not (Test-Path (Join-Path $DistRoot 'index.html'))) { throw 'No existe dist/index.html. Compile primero.' }
if ([string]::IsNullOrWhiteSpace($BucketName) -or [string]::IsNullOrWhiteSpace($Region)) { throw 'BucketName y Region son obligatorios.' }
if ($InvalidateCloudFront -and [string]::IsNullOrWhiteSpace($DistributionId)) { throw 'DistributionId es obligatorio para invalidar CloudFront.' }
if (-not (Get-Command aws -ErrorAction SilentlyContinue)) { throw 'Instale y configure AWS CLI v2.' }

$AwsArgs = @('--region', $Region, '--profile', $Profile)
$SyncArgs = @('s3', 'sync', $DistRoot, "s3://$BucketName", '--no-progress') + $AwsArgs
$Routes = @(
    'login', 'admin', 'admin/users', 'admin/students', 'admin/teachers', 'admin/courses', 'admin/enrollments', 'admin/teacher-assignments', 'admin/reports', 'admin/profile',
    'teacher', 'teacher/courses', 'teacher/modules', 'teacher/materials', 'teacher/assignments', 'teacher/exams', 'teacher/grades', 'teacher/live-classes', 'teacher/attendance', 'teacher/reports', 'teacher/profile',
    'student', 'student/courses', 'student/content', 'student/materials', 'student/assignments', 'student/exams', 'student/grades', 'student/live-classes', 'student/attendance', 'student/progress', 'student/profile'
)

if ($Execute) {
    aws @SyncArgs
    if ($LASTEXITCODE -ne 0) { throw 'Falló la sincronización de artefactos a S3.' }
    foreach ($Route in $Routes) {
        aws s3 cp (Join-Path $DistRoot 'index.html') "s3://$BucketName/$Route" --content-type 'text/html; charset=utf-8' --cache-control 'no-cache' @AwsArgs
        if ($LASTEXITCODE -ne 0) { throw "Falló la publicación del fallback de navegación: $Route" }
    }
    if ($InvalidateCloudFront) {
        aws cloudfront create-invalidation --distribution-id $DistributionId --paths '/*' --profile $Profile
        if ($LASTEXITCODE -ne 0) { throw 'Falló la solicitud de invalidación CloudFront.' }
    }
    Write-Host 'Publicación solicitada. Los objetos se cargaron al bucket indicado.'
} else {
    Write-Host 'Modo de revisión local; no se llamó a AWS.'
    Write-Host "Comando de sincronización (sin --delete): aws $($SyncArgs -join ' ')"
    Write-Host "Se generarían $($Routes.Count) objetos index.html de fallback para las rutas BrowserRouter."
    if ($InvalidateCloudFront) { Write-Host "Se prepararía invalidación CloudFront para $DistributionId con /*." }
    Write-Host 'Agregue -Execute únicamente para solicitar la publicación real.'
}
