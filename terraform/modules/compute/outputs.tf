output "url_repositorio_ecr_api" {
  description = "URL del repositorio ECR para la imagen del backend."
  value       = aws_ecr_repository.api.repository_url
}

output "id_cluster_ecs" {
  description = "Identificador del clúster ECS del entorno."
  value       = aws_ecs_cluster.principal.id
}

output "nombre_servicio_ecs_api" {
  description = "Nombre del servicio ECS que mantiene la API."
  value       = aws_ecs_service.api.name
}

output "dns_balanceador_api" {
  description = "Nombre DNS del balanceador público de la API."
  value       = aws_lb.api.dns_name
}

output "arn_grupo_logs_api" {
  description = "ARN del grupo de CloudWatch Logs utilizado por la API."
  value       = aws_cloudwatch_log_group.api.arn
}

output "arn_listener_https_api" {
  description = "ARN del listener HTTPS utilizado como destino de integración privada de API Gateway."
  value       = aws_lb_listener.https.arn
}

output "arn_balanceador_api" {
  description = "ARN del Application Load Balancer del backend."
  value       = aws_lb.api.arn
}
