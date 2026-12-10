output "id_user_pool" {
  description = "Identificador del Cognito User Pool."
  value       = aws_cognito_user_pool.lms.id
}

output "arn_user_pool" {
  description = "ARN del Cognito User Pool."
  value       = aws_cognito_user_pool.lms.arn
}

output "id_cliente" {
  description = "Identificador del cliente público Cognito."
  value       = aws_cognito_user_pool_client.aplicacion.id
}

output "emisor_jwt" {
  description = "Issuer URL para validar tokens JWT de Cognito."
  value       = "https://cognito-idp.${var.aws_region}.amazonaws.com/${aws_cognito_user_pool.lms.id}"
}
