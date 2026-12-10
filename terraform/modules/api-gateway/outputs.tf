output "id_api" {
  description = "Identificador de la HTTP API."
  value       = aws_apigatewayv2_api.http.id
}

output "url_invocacion" {
  description = "URL de invocación de la etapa API Gateway."
  value       = "${aws_apigatewayv2_api.http.api_endpoint}/${aws_apigatewayv2_stage.api.name}"
}

output "id_vpc_link" {
  description = "Identificador del VPC Link hacia el ALB."
  value       = aws_apigatewayv2_vpc_link.api.id
}

output "id_grupo_vpc_link" {
  description = "Security Group de las interfaces de red del VPC Link."
  value       = aws_security_group.vpc_link.id
}

output "arn_listener_destino" {
  description = "ARN del listener del ALB configurado como destino de la integración privada."
  value       = aws_apigatewayv2_integration.alb.integration_uri
}
