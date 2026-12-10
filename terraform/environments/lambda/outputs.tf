output "arns_funciones" {
  description = "ARN de las funciones Lambda creadas por el entorno."
  value       = module.lambda.arns_funciones
}

output "nombres_roles_ejecucion" {
  description = "Roles IAM independientes asociados a cada función."
  value       = { for key, role in aws_iam_role.ejecucion : key => role.name }
}

output "nombres_grupos_logs" {
  description = "Grupos de logs creados para las funciones."
  value       = { for key, group in aws_cloudwatch_log_group.lambda : key => group.name }
}

output "arns_reglas_eventbridge" {
  description = "ARN de las reglas de programación habilitadas o deshabilitadas."
  value       = { for key, rule in aws_cloudwatch_event_rule.programada : key => rule.arn }
}

output "buckets_con_notificaciones_s3" {
  description = "Buckets existentes donde se configuraron notificaciones Lambda."
  value       = { for key, notification in aws_s3_bucket_notification.lambda : key => notification.bucket }
}
