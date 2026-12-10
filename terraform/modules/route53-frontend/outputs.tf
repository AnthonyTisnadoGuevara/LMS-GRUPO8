output "fqdn_registros" {
  description = "Nombres DNS de los alias creados para CloudFront."
  value       = [for registro in aws_route53_record.frontend : registro.fqdn]
}
