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
  description = "URL del repositorio ECR si se configura el backend ECS."
  value       = try(module.compute["principal"].url_repositorio_ecr_api, null)
}

output "dns_balanceador_api" {
  description = "DNS del balanceador si se configura el backend ECS."
  value       = try(module.compute["principal"].dns_balanceador_api, null)
}

output "endpoint_aurora_writer" {
  description = "Endpoint Writer privado de Aurora cuando se configura el módulo."
  value       = try(module.database["principal"].endpoint_writer, null)
}

output "arn_secreto_aurora_maestro" {
  description = "ARN del secreto maestro creado por RDS; no es el secreto de aplicación requerido por ECS."
  value       = try(module.database["principal"].arn_secreto_administrador, null)
  sensitive   = true
}

output "id_user_pool_cognito" {
  description = "ID del User Pool Cognito cuando se configura el módulo."
  value       = try(module.cognito["principal"].id_user_pool, null)
}

output "id_cliente_cognito" {
  description = "ID del cliente público Cognito cuando se configura el módulo."
  value       = try(module.cognito["principal"].id_cliente, null)
}

output "ruta_health_check_api" {
  description = "Ruta de salud configurada en el Target Group cuando ECS está habilitado."
  value       = try(module.compute["principal"].ruta_health_check_api, null)
}

output "arn_rol_tarea_api" {
  description = "ARN del rol de aplicación ECS cuando está habilitado el backend."
  value       = try(module.compute["principal"].arn_rol_tarea, null)
}

output "arn_rol_tarea_definicion_api" {
  description = "ARN del Task Role asociado a la Task Definition cuando ECS está habilitado."
  value       = try(module.compute["principal"].arn_rol_tarea_definicion, null)
}
