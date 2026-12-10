output "id_grupo_balanceador" {
  description = "Identificador del grupo de seguridad del balanceador."
  value       = aws_security_group.balanceador.id
}

output "id_grupo_aplicacion" {
  description = "Identificador del grupo de seguridad de la API."
  value       = aws_security_group.aplicacion.id
}

output "id_grupo_datos" {
  description = "Identificador del grupo de seguridad de PostgreSQL."
  value       = aws_security_group.datos.id
}
