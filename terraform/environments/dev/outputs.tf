output "id_vpc" {
  description = "Identificador de la VPC del entorno de desarrollo."
  value       = module.networking.id_vpc
}

output "cidr_vpc" {
  description = "Bloque CIDR IPv4 de la VPC del entorno de desarrollo."
  value       = module.networking.cidr_vpc
}

output "nombre_vpc" {
  description = "Nombre de la VPC del entorno de desarrollo."
  value       = module.networking.nombre_vpc
}
