output "nombre_stream" {
  description = "Nombre del stream Kinesis Video creado por esta configuración."
  value       = module.kinesis_demo.nombres_flujos[var.nombre_flujo]
}

output "arn_stream" {
  description = "ARN del stream Kinesis Video creado por esta configuración."
  value       = module.kinesis_demo.arns_flujos[var.nombre_flujo]
}

output "arn_politica_productor" {
  description = "ARN de la politica acotada para publicar en el stream de demostracion."
  value       = aws_iam_policy.productor_kinesis_demo.arn
}

output "arn_politica_lector" {
  description = "ARN de la politica acotada para consultar el stream de demostracion."
  value       = aws_iam_policy.lector_kinesis_demo.arn
}
