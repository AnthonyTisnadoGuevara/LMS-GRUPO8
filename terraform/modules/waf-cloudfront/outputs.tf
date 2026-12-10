output "arn_web_acl" {
  description = "ARN de la Web ACL global de CloudFront."
  value       = aws_wafv2_web_acl.frontend.arn
}

output "id_web_acl" {
  description = "Identificador de la Web ACL global de CloudFront."
  value       = aws_wafv2_web_acl.frontend.id
}
