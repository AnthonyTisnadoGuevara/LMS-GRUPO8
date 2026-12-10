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

module "database" {
  for_each = var.configuracion_aurora == null ? {} : { principal = var.configuracion_aurora }
  source   = "../../modules/database"

  nombre_proyecto                          = var.nombre_proyecto
  entorno                                  = var.entorno
  ids_subredes_privadas_datos              = module.networking.ids_subredes_privadas_datos
  zonas_disponibilidad                     = var.zonas_disponibilidad
  id_grupo_seguridad_datos                 = module.security.id_grupo_datos
  version_motor                            = each.value.version_motor
  nombre_base_datos                        = each.value.nombre_base_datos
  usuario_administrador                    = each.value.usuario_administrador
  puerto_postgresql                        = each.value.puerto_postgresql
  clase_instancia_writer                   = each.value.clase_instancia_writer
  clase_instancia_reader                   = each.value.clase_instancia_reader
  retencion_backups_dias                   = each.value.retencion_backups_dias
  ventana_backup                           = each.value.ventana_backup
  ventana_mantenimiento                    = each.value.ventana_mantenimiento
  exportaciones_logs                       = each.value.exportaciones_logs
  aplicar_cambios_inmediatamente           = each.value.aplicar_cambios_inmediatamente
  permitir_actualizacion_mayor             = each.value.permitir_actualizacion_mayor
  actualizar_version_menor_automaticamente = each.value.actualizar_version_menor_automaticamente
  prioridad_promocion_reader               = each.value.prioridad_promocion_reader
  identificador_snapshot_final             = each.value.identificador_snapshot_final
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

module "compute" {
  for_each = var.configuracion_api == null ? {} : { principal = var.configuracion_api }
  source   = "../../modules/compute"

  nombre_proyecto                        = var.nombre_proyecto
  entorno                                = var.entorno
  aws_region                             = var.aws_region
  id_vpc                                 = module.networking.id_vpc
  ids_subredes_publicas                  = module.networking.ids_subredes_publicas
  ids_subredes_privadas_aplicaciones     = module.networking.ids_subredes_privadas_aplicaciones
  ids_tablas_rutas_privadas_aplicaciones = module.networking.ids_tablas_rutas_privadas_aplicaciones
  id_grupo_balanceador                   = module.security.id_grupo_balanceador
  id_grupo_aplicacion                    = module.security.id_grupo_aplicacion
  imagen_tag                             = each.value.imagen_tag
  certificado_tls_arn                    = each.value.certificado_tls_arn
  origen_frontend                        = each.value.origen_frontend
  cpu_tarea                              = each.value.cpu_tarea
  memoria_tarea                          = each.value.memoria_tarea
  cantidad_deseada                       = each.value.cantidad_deseada
  retencion_logs_dias                    = each.value.retencion_logs_dias
  database_provider                      = each.value.database_provider
  auth_provider                          = each.value.auth_provider
  aurora_secret_arn                      = each.value.aurora_secret_arn
  aurora_ssl_root_cert                   = each.value.aurora_ssl_root_cert
  aurora_db_host                         = var.configuracion_aurora == null ? "" : module.database["principal"].endpoint_writer
  aurora_db_port                         = var.configuracion_aurora == null ? "" : tostring(module.database["principal"].puerto)
  aurora_db_name                         = var.configuracion_aurora == null ? "" : var.configuracion_aurora.nombre_base_datos
  cognito_region                         = var.configuracion_cognito == null ? "" : var.aws_region
  cognito_user_pool_id                   = var.configuracion_cognito == null ? "" : module.cognito["principal"].id_user_pool
  cognito_app_client_id                  = var.configuracion_cognito == null ? "" : module.cognito["principal"].id_cliente
  secretos_arn                           = each.value.secretos_arn
}
