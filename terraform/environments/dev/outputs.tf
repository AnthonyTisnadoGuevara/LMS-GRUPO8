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

output "id_internet_gateway" {
  description = "Identificador del Internet Gateway del entorno de desarrollo."
  value       = module.networking.id_internet_gateway
}

output "ids_subredes_publicas" {
  description = "Identificadores de las subredes públicas del entorno de desarrollo."
  value       = module.networking.ids_subredes_publicas
}

output "cidr_subredes_publicas" {
  description = "Bloques CIDR de las subredes públicas del entorno de desarrollo."
  value       = module.networking.cidr_subredes_publicas
}

output "ids_subredes_privadas_aplicaciones" {
  description = "Identificadores de las subredes privadas de aplicaciones."
  value       = module.networking.ids_subredes_privadas_aplicaciones
}

output "cidr_subredes_privadas_aplicaciones" {
  description = "Bloques CIDR de las subredes privadas de aplicaciones."
  value       = module.networking.cidr_subredes_privadas_aplicaciones
}

output "ids_subredes_privadas_datos" {
  description = "Identificadores de las subredes privadas de datos."
  value       = module.networking.ids_subredes_privadas_datos
}

output "cidr_subredes_privadas_datos" {
  description = "Bloques CIDR de las subredes privadas de datos."
  value       = module.networking.cidr_subredes_privadas_datos
}

output "id_tabla_rutas_publicas" {
  description = "Identificador de la tabla de rutas públicas."
  value       = module.networking.id_tabla_rutas_publicas
}

output "id_tabla_rutas_privadas_aplicaciones" {
  description = "Identificador de la tabla de rutas privadas de aplicaciones."
  value       = module.networking.id_tabla_rutas_privadas_aplicaciones
}

output "id_tabla_rutas_privadas_datos" {
  description = "Identificador de la tabla de rutas privadas de datos."
  value       = module.networking.id_tabla_rutas_privadas_datos
}

output "nat_gateway_habilitado" {
  description = "Indica si el entorno crea un NAT Gateway para las subredes de aplicaciones."
  value       = module.networking.nat_gateway_habilitado
}

output "id_nat_gateway" {
  description = "Identificador del NAT Gateway; null cuando el recurso no se crea."
  value       = module.networking.id_nat_gateway
}

output "id_grupo_balanceador" {
  description = "Identificador del grupo de seguridad del balanceador."
  value       = module.security.id_grupo_balanceador
}

output "id_grupo_aplicacion" {
  description = "Identificador del grupo de seguridad de la API."
  value       = module.security.id_grupo_aplicacion
}

output "id_grupo_datos" {
  description = "Identificador del grupo de seguridad de PostgreSQL."
  value       = module.security.id_grupo_datos
}
