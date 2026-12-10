output "nombre_stream" {
  description = "Nombre del stream Kinesis Video creado por esta configuración."
  value       = module.kinesis_demo.nombres_flujos[var.nombre_flujo]
}

output "arn_stream" {
  description = "ARN del stream Kinesis Video creado por esta configuración."
  value       = module.kinesis_demo.arns_flujos[var.nombre_flujo]
}
