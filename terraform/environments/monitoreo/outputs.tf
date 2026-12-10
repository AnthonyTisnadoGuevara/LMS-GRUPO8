output "nombres_grupos_logs" {
  description = "Nombres de grupos de logs creados o referenciados por el módulo."
  value       = module.monitoreo.nombres_grupos_logs
}

output "arns_grupos_logs" {
  description = "ARN de grupos de logs creados o referenciados por el módulo."
  value       = module.monitoreo.arns_grupos_logs
}

output "nombre_dashboard" {
  description = "Nombre del dashboard si fue habilitado."
  value       = module.monitoreo.nombre_dashboard
}

output "contenido_dashboard" {
  description = "JSON de widgets y dimensiones métricas configuradas para el dashboard."
  value       = module.monitoreo.contenido_dashboard
}

output "nombres_alarmas" {
  description = "Mapa de alarmas habilitadas para recursos configurados."
  value       = module.monitoreo.nombres_alarmas
}

output "acciones_alarmas_habilitadas" {
  description = "Indica si CloudWatch enviará acciones al tópico SNS existente configurado."
  value       = module.monitoreo.acciones_alarmas_habilitadas
}
