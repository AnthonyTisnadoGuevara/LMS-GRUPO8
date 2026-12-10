resource "aws_cognito_user_pool" "lms" {
  name                     = var.nombre_user_pool
  username_attributes      = var.atributos_usuario
  auto_verified_attributes = var.atributos_verificados
  mfa_configuration        = var.configuracion_mfa
  deletion_protection      = var.proteccion_eliminacion

  password_policy {
    minimum_length                   = var.politica_contrasenas.longitud_minima
    require_lowercase                = var.politica_contrasenas.requiere_minusculas
    require_numbers                  = var.politica_contrasenas.requiere_numeros
    require_symbols                  = var.politica_contrasenas.requiere_simbolos
    require_uppercase                = var.politica_contrasenas.requiere_mayusculas
    temporary_password_validity_days = var.politica_contrasenas.vigencia_temporal_dias
  }

  tags = {
    Name     = var.nombre_user_pool
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_cognito_user_pool_client" "aplicacion" {
  name                                 = var.nombre_cliente
  user_pool_id                         = aws_cognito_user_pool.lms.id
  generate_secret                      = false
  prevent_user_existence_errors        = "ENABLED"
  enable_token_revocation              = true
  explicit_auth_flows                  = var.flujos_autenticacion
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = var.flujos_oauth
  allowed_oauth_scopes                 = var.alcances_oauth
  supported_identity_providers         = var.proveedores_identidad
  callback_urls                        = var.urls_callback
  logout_urls                          = var.urls_cierre_sesion
  access_token_validity                = var.validez_token_acceso
  id_token_validity                    = var.validez_token_id
  refresh_token_validity               = var.validez_token_actualizacion

  token_validity_units {
    access_token  = var.unidad_token_acceso
    id_token      = var.unidad_token_id
    refresh_token = var.unidad_token_actualizacion
  }
}
