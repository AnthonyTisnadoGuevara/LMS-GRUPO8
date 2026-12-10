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

output "ids_tablas_rutas_privadas_aplicaciones" {
  description = "Identificadores de las tablas de rutas privadas de aplicaciones, en el orden de las zonas de disponibilidad."
  value       = module.networking.ids_tablas_rutas_privadas_aplicaciones
}

output "id_tabla_rutas_privadas_datos" {
  description = "Identificador de la tabla de rutas privadas de datos."
  value       = module.networking.id_tabla_rutas_privadas_datos
}

output "nat_por_zona" {
  description = "Identificadores y rutas de los NAT Gateway y sus Elastic IP, asociados por zona de disponibilidad."
  value       = module.networking.nat_por_zona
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

output "url_repositorio_ecr_api" {
  description = "URL del repositorio ECR de la API del entorno de desarrollo."
  value       = module.compute.url_repositorio_ecr_api
}

output "id_cluster_ecs" {
  description = "Identificador del clúster ECS del entorno de desarrollo."
  value       = module.compute.id_cluster_ecs
}

output "nombre_servicio_ecs_api" {
  description = "Nombre del servicio ECS del backend."
  value       = module.compute.nombre_servicio_ecs_api
}

output "dns_balanceador_api" {
  description = "Nombre DNS del balanceador HTTPS del backend."
  value       = module.compute.dns_balanceador_api
}

output "arn_grupo_logs_api" {
  description = "ARN del grupo de CloudWatch Logs de la API."
  value       = module.compute.arn_grupo_logs_api
}

output "identificador_cluster_aurora" {
  description = "Identificador del clúster Aurora PostgreSQL del entorno dev."
  value       = module.database.identificador_cluster
}

output "endpoint_writer_aurora" {
  description = "Endpoint Writer del clúster Aurora PostgreSQL."
  value       = module.database.endpoint_writer
}

output "endpoint_reader_aurora" {
  description = "Endpoint Reader del clúster Aurora PostgreSQL."
  value       = module.database.endpoint_reader
}

output "puerto_aurora" {
  description = "Puerto PostgreSQL del clúster Aurora."
  value       = module.database.puerto
}

output "arn_secreto_administrador_aurora" {
  description = "ARN del secreto maestro administrado por RDS; no expone el valor."
  value       = module.database.arn_secreto_administrador
  sensitive   = true
}
