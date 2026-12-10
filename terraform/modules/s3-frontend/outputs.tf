output "id_bucket" {
  description = "Identificador del bucket privado del frontend."
  value       = aws_s3_bucket.frontend.id
}

output "arn_bucket" {
  description = "ARN del bucket privado del frontend."
  value       = aws_s3_bucket.frontend.arn
}

output "dominio_bucket" {
  description = "Dominio regional REST del bucket para usar como origen S3 de CloudFront."
  value       = aws_s3_bucket.frontend.bucket_regional_domain_name
}

output "bloqueo_acceso_publico" {
  description = "Configuración de bloqueo de acceso público del bucket."
  value = {
    bloquear_acls_publicas      = aws_s3_bucket_public_access_block.frontend.block_public_acls
    bloquear_politicas_publicas = aws_s3_bucket_public_access_block.frontend.block_public_policy
    ignorar_acls_publicas       = aws_s3_bucket_public_access_block.frontend.ignore_public_acls
    restringir_buckets_publicos = aws_s3_bucket_public_access_block.frontend.restrict_public_buckets
  }
}

output "algoritmo_cifrado" {
  description = "Algoritmo de cifrado SSE configurado para los objetos nuevos."
  value       = one([for regla in aws_s3_bucket_server_side_encryption_configuration.frontend.rule : regla.apply_server_side_encryption_by_default[0].sse_algorithm])
}

output "versionado" {
  description = "Estado de versionado del bucket."
  value       = aws_s3_bucket_versioning.frontend.versioning_configuration[0].status
}
