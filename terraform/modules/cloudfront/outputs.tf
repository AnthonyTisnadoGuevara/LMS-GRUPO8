output "id_distribucion" {
  description = "Identificador de la distribución CloudFront."
  value       = aws_cloudfront_distribution.frontend.id
}

output "arn_distribucion" {
  description = "ARN de la distribución CloudFront."
  value       = aws_cloudfront_distribution.frontend.arn
}

output "dominio_distribucion" {
  description = "Nombre DNS asignado por CloudFront a la distribución."
  value       = aws_cloudfront_distribution.frontend.domain_name
}

output "id_zona_alias" {
  description = "ID de la zona hospedada de CloudFront usado como destino de alias Route 53."
  value       = aws_cloudfront_distribution.frontend.hosted_zone_id
}

output "arn_certificado_acm" {
  description = "ARN del certificado utilizado por la distribución."
  value       = var.arn_certificado_acm
}
