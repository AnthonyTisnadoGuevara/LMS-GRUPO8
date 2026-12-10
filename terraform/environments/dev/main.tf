provider "aws" {
  region = var.aws_region
}

provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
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
  puerto_postgresql  = var.puerto_postgresql_aurora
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
  database_provider                      = var.database_provider
  auth_provider                          = var.auth_provider
  aurora_secret_arn                      = var.aurora_secret_arn
  aurora_ssl_root_cert                   = var.aurora_ssl_root_cert
  aurora_db_host                         = module.database.endpoint_writer
  aurora_db_port                         = tostring(module.database.puerto)
  aurora_db_name                         = var.nombre_base_datos_aurora
  cognito_region                         = var.configuracion_cognito == null ? "" : var.aws_region
  cognito_user_pool_id                   = var.configuracion_cognito == null ? "" : module.cognito["principal"].id_user_pool
  cognito_app_client_id                  = var.configuracion_cognito == null ? "" : module.cognito["principal"].id_cliente
  secretos_arn = {
    SUPABASE_DB_URL             = var.secreto_db_url_arn
    SUPABASE_DB_USERNAME        = var.secreto_db_usuario_arn
    SUPABASE_DB_PASSWORD        = var.secreto_db_contrasena_arn
    SUPABASE_MIGRATION_USERNAME = var.secreto_migracion_usuario_arn
    SUPABASE_MIGRATION_PASSWORD = var.secreto_migracion_contrasena_arn
    JWT_SECRET                  = var.secreto_jwt_arn
  }
}

module "database" {
  source = "../../modules/database"

  nombre_proyecto                          = var.nombre_proyecto
  entorno                                  = var.entorno
  ids_subredes_privadas_datos              = module.networking.ids_subredes_privadas_datos
  zonas_disponibilidad                     = var.zonas_disponibilidad
  id_grupo_seguridad_datos                 = module.security.id_grupo_datos
  version_motor                            = var.version_motor_aurora
  nombre_base_datos                        = var.nombre_base_datos_aurora
  usuario_administrador                    = var.usuario_administrador_aurora
  puerto_postgresql                        = var.puerto_postgresql_aurora
  clase_instancia_writer                   = var.clase_instancia_writer_aurora
  clase_instancia_reader                   = var.clase_instancia_reader_aurora
  retencion_backups_dias                   = var.retencion_backups_aurora_dias
  ventana_backup                           = var.ventana_backup_aurora
  ventana_mantenimiento                    = var.ventana_mantenimiento_aurora
  exportaciones_logs                       = var.exportaciones_logs_aurora
  aplicar_cambios_inmediatamente           = var.aplicar_cambios_aurora_inmediatamente
  permitir_actualizacion_mayor             = var.permitir_actualizacion_mayor_aurora
  actualizar_version_menor_automaticamente = var.actualizar_version_menor_aurora_automaticamente
  prioridad_promocion_reader               = var.prioridad_promocion_reader_aurora
  identificador_snapshot_final             = var.identificador_snapshot_final_aurora
}

module "s3_frontend" {
  for_each = var.configuracion_frontend == null ? {} : { principal = var.configuracion_frontend }
  source   = "../../modules/s3-frontend"

  nombre_bucket   = each.value.nombre_bucket
  nombre_proyecto = var.nombre_proyecto
  entorno         = var.entorno
}

module "waf_cloudfront" {
  for_each = var.configuracion_frontend == null ? {} : { principal = var.configuracion_frontend }
  source   = "../../modules/waf-cloudfront"
  providers = {
    aws = aws.virginia
  }

  nombre_acl                   = "${var.nombre_proyecto}-${var.entorno}-frontend"
  nombre_proyecto              = var.nombre_proyecto
  entorno                      = var.entorno
  solicitudes_maximas_por_ip   = each.value.solicitudes_maximas_por_ip
  prioridad_limite_solicitudes = each.value.prioridad_limite_solicitudes
  grupos_reglas_administradas  = each.value.grupos_reglas_administradas
}

module "cloudfront_frontend" {
  for_each = var.configuracion_frontend == null ? {} : { principal = var.configuracion_frontend }
  source   = "../../modules/cloudfront"

  nombre_proyecto     = var.nombre_proyecto
  entorno             = var.entorno
  id_bucket           = module.s3_frontend[each.key].id_bucket
  arn_bucket          = module.s3_frontend[each.key].arn_bucket
  dominio_bucket      = module.s3_frontend[each.key].dominio_bucket
  dominios            = each.value.dominios
  arn_certificado_acm = each.value.arn_certificado_acm
  arn_web_acl         = module.waf_cloudfront[each.key].arn_web_acl
  clase_precio        = each.value.clase_precio
  ttl_minimo          = each.value.ttl_minimo
  ttl_predeterminado  = each.value.ttl_predeterminado
  ttl_maximo          = each.value.ttl_maximo
}

module "route53_frontend" {
  for_each = var.configuracion_frontend == null ? {} : { principal = var.configuracion_frontend }
  source   = "../../modules/route53-frontend"

  id_zona_hospedada        = each.value.id_zona_hospedada
  nombres_registro         = each.value.nombres_registro
  tipos_registro           = each.value.tipos_registro
  dominio_cloudfront       = module.cloudfront_frontend[each.key].dominio_distribucion
  id_zona_alias_cloudfront = module.cloudfront_frontend[each.key].id_zona_alias
}

module "cognito" {
  for_each = var.configuracion_cognito == null ? {} : { principal = var.configuracion_cognito }
  source   = "../../modules/cognito"

  nombre_proyecto             = var.nombre_proyecto
  entorno                     = var.entorno
  aws_region                  = var.aws_region
  nombre_user_pool            = each.value.nombre_user_pool
  nombre_cliente              = each.value.nombre_cliente
  atributos_usuario           = each.value.atributos_usuario
  atributos_verificados       = each.value.atributos_verificados
  configuracion_mfa           = each.value.configuracion_mfa
  proteccion_eliminacion      = each.value.proteccion_eliminacion
  politica_contrasenas        = each.value.politica_contrasenas
  flujos_autenticacion        = each.value.flujos_autenticacion
  flujos_oauth                = each.value.flujos_oauth
  alcances_oauth              = each.value.alcances_oauth
  proveedores_identidad       = each.value.proveedores_identidad
  urls_callback               = each.value.urls_callback
  urls_cierre_sesion          = each.value.urls_cierre_sesion
  validez_token_acceso        = each.value.validez_token_acceso
  validez_token_id            = each.value.validez_token_id
  validez_token_actualizacion = each.value.validez_token_actualizacion
  unidad_token_acceso         = each.value.unidad_token_acceso
  unidad_token_id             = each.value.unidad_token_id
  unidad_token_actualizacion  = each.value.unidad_token_actualizacion
}

module "api_gateway" {
  for_each = var.configuracion_api_gateway == null ? {} : { principal = var.configuracion_api_gateway }
  source   = "../../modules/api-gateway"

  nombre_proyecto                    = var.nombre_proyecto
  entorno                            = var.entorno
  id_vpc                             = module.networking.id_vpc
  ids_subredes_privadas_aplicaciones = module.networking.ids_subredes_privadas_aplicaciones
  id_grupo_balanceador               = module.security.id_grupo_balanceador
  arn_listener_https_alb             = module.compute.arn_listener_https_api
  nombre_servidor_tls_alb            = each.value.nombre_servidor_tls_alb
  emisor_jwt_cognito                 = module.cognito["principal"].emisor_jwt
  audiencia_jwt_cognito              = module.cognito["principal"].id_cliente
  clave_ruta                         = each.value.clave_ruta
  nombre_etapa                       = each.value.nombre_etapa
}

module "eventbridge" {
  for_each   = var.configuracion_eventbridge == null ? {} : { principal = var.configuracion_eventbridge }
  source     = "../../modules/eventbridge"
  nombre_bus = each.value.nombre_bus
  reglas     = each.value.reglas
  destinos   = each.value.destinos
}

module "lambda" {
  for_each             = var.configuracion_lambda == null ? {} : { principal = var.configuracion_lambda }
  source               = "../../modules/lambda"
  funciones            = each.value.funciones
  permisos_eventbridge = each.value.permisos_eventbridge
}

module "sns" {
  for_each      = var.configuracion_sns == null ? {} : { principal = var.configuracion_sns }
  source        = "../../modules/sns"
  nombre        = each.value.nombre
  id_clave_kms  = each.value.id_clave_kms
  suscripciones = each.value.suscripciones
}

module "kinesis_video" {
  for_each = var.configuracion_kinesis_video == null ? {} : { principal = var.configuracion_kinesis_video }
  source   = "../../modules/kinesis-video"
  flujos   = each.value.flujos
}

module "backup" {
  for_each         = var.configuracion_backup == null ? {} : { principal = var.configuracion_backup }
  source           = "../../modules/backup"
  nombre_vault     = each.value.nombre_vault
  nombre_plan      = each.value.nombre_plan
  nombre_regla     = each.value.nombre_regla
  nombre_seleccion = each.value.nombre_seleccion
  arn_rol_backup   = each.value.arn_rol_backup
  arns_recursos = setunion(
    toset([module.database.arn_cluster]),
    each.value.incluir_bucket && var.configuracion_frontend != null ? toset([module.s3_frontend["principal"].arn_bucket]) : toset([]),
    each.value.arns_recursos_adicionales
  )
  programacion               = each.value.programacion
  ventana_inicio_minutos     = each.value.ventana_inicio_minutos
  ventana_completado_minutos = each.value.ventana_completado_minutos
  backup_continuo            = each.value.backup_continuo
  retencion_dias             = each.value.retencion_dias
  arn_clave_kms              = each.value.arn_clave_kms
}
