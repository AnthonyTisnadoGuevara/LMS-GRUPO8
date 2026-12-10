provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "../../modules/networking"

  nombre_proyecto                     = var.nombre_proyecto
  entorno                             = var.entorno
  aws_region                          = var.aws_region
  cidr_vpc                            = var.cidr_vpc
  zonas_disponibilidad                = var.zonas_disponibilidad
  cidr_subredes_publicas              = var.cidr_subredes_publicas
  cidr_subredes_privadas_aplicaciones = var.cidr_subredes_privadas_aplicaciones
  cidr_subredes_privadas_datos        = var.cidr_subredes_privadas_datos
}

module "security" {
  source = "../../modules/security"

  id_vpc             = module.networking.id_vpc
  nombre_proyecto    = var.nombre_proyecto
  entorno            = var.entorno
  cidr_entrada_https = var.cidr_entrada_https
}

module "compute" {
  source = "../../modules/compute"

  nombre_proyecto                        = var.nombre_proyecto
  entorno                                = var.entorno
  aws_region                             = var.aws_region
  id_vpc                                 = module.networking.id_vpc
  ids_subredes_publicas                  = module.networking.ids_subredes_publicas
  ids_subredes_privadas_aplicaciones     = module.networking.ids_subredes_privadas_aplicaciones
  ids_tablas_rutas_privadas_aplicaciones = module.networking.ids_tablas_rutas_privadas_aplicaciones
  id_grupo_balanceador                   = module.security.id_grupo_balanceador
  id_grupo_aplicacion                    = module.security.id_grupo_aplicacion
  imagen_tag                             = var.imagen_api_tag
  certificado_tls_arn                    = var.certificado_tls_arn
  origen_frontend                        = var.origen_frontend
  cpu_tarea                              = var.cpu_tarea_api
  memoria_tarea                          = var.memoria_tarea_api
  cantidad_deseada                       = var.cantidad_deseada_api
  retencion_logs_dias                    = var.retencion_logs_dias
  secretos_arn = {
    SUPABASE_DB_URL       = var.secreto_db_url_arn
    SUPABASE_DB_USERNAME  = var.secreto_db_usuario_arn
    SUPABASE_DB_PASSWORD  = var.secreto_db_contrasena_arn
    DB_MIGRATION_USERNAME = var.secreto_migracion_usuario_arn
    DB_MIGRATION_PASSWORD = var.secreto_migracion_contrasena_arn
    JWT_SECRET            = var.secreto_jwt_arn
  }
}
