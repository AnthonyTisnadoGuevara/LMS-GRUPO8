resource "aws_vpc" "principal" {
  cidr_block           = var.cidr_vpc
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-vpc"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

output "id_vpc" {
  description = "Identificador de la VPC creada para el entorno."
  value       = aws_vpc.principal.id
}

output "cidr_vpc" {
  description = "Bloque CIDR IPv4 de la VPC creada."
  value       = aws_vpc.principal.cidr_block
}

output "nombre_vpc" {
  description = "Nombre asignado a la VPC mediante la etiqueta Name."
  value       = aws_vpc.principal.tags["Name"]
}
