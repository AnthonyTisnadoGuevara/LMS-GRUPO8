output "nombres_grupos_logs" {
  description = "Nombres de grupos nuevos o preexistentes configurados; no implica que existan en AWS salvo que se creen o resuelvan como data source."
  value = merge(
    { for clave, grupo in aws_cloudwatch_log_group.nuevo : clave => grupo.name },
    { for clave, grupo in data.aws_cloudwatch_log_group.existente : clave => grupo.name }
  )
}

output "arns_grupos_logs" {
  description = "ARN de los grupos de logs nuevos o preexistentes referenciados."
  value = merge(
    { for clave, grupo in aws_cloudwatch_log_group.nuevo : clave => grupo.arn },
    { for clave, grupo in data.aws_cloudwatch_log_group.existente : clave => grupo.arn }
  )
}

output "nombre_dashboard" {
  description = "Nombre del dashboard cuando está habilitado; null si no hay secciones habilitadas o no se configuró nombre."
  value       = try(aws_cloudwatch_dashboard.this[0].dashboard_name, null)
}

output "contenido_dashboard" {
  description = "JSON del dashboard cuando está habilitado; null cuando no hay widget activo."
  value       = try(aws_cloudwatch_dashboard.this[0].dashboard_body, null)
}

output "nombres_alarmas" {
  description = "Nombres de alarmas habilitadas para las secciones configuradas."
  value       = { for clave, alarma in aws_cloudwatch_metric_alarm.this : clave => alarma.alarm_name }
}

output "acciones_alarmas_habilitadas" {
  description = "Indica si las alarmas notifican al tópico SNS existente configurado."
  value       = var.arn_topic_sns != null
}
