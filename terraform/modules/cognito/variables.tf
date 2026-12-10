variable "nombre_proyecto" {
  description = "Nombre del proyecto usado en las etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenecen el User Pool y su cliente."
  type        = string
}

variable "aws_region" {
  description = "Región de AWS del User Pool Cognito."
  type        = string
}

variable "nombre_user_pool" {
  description = "Nombre aprobado para el Cognito User Pool."
  type        = string
}

variable "nombre_cliente" {
  description = "Nombre aprobado para el cliente público del frontend."
  type        = string
}

variable "atributos_usuario" {
  description = "Atributos aprobados para identificar a los usuarios del User Pool."
  type        = list(string)
}

variable "atributos_verificados" {
  description = "Atributos que Cognito debe verificar durante el registro o actualización."
  type        = list(string)
}

variable "configuracion_mfa" {
  description = "Configuración MFA aprobada para el User Pool."
  type        = string

  validation {
    condition     = contains(["OFF", "ON", "OPTIONAL"], var.configuracion_mfa)
    error_message = "La configuración MFA debe ser OFF, ON u OPTIONAL."
  }
}

variable "proteccion_eliminacion" {
  description = "Modo de protección contra eliminación aprobado para el User Pool."
  type        = string

  validation {
    condition     = contains(["ACTIVE", "INACTIVE"], var.proteccion_eliminacion)
    error_message = "La protección contra eliminación debe ser ACTIVE o INACTIVE."
  }
}

variable "politica_contrasenas" {
  description = "Requisitos aprobados para contraseñas permanentes y temporales."
  type = object({
    longitud_minima        = number
    requiere_minusculas    = bool
    requiere_numeros       = bool
    requiere_simbolos      = bool
    requiere_mayusculas    = bool
    vigencia_temporal_dias = number
  })
}

variable "flujos_autenticacion" {
  description = "Flujos de autenticación explícitos habilitados para el cliente SPA."
  type        = list(string)
}

variable "flujos_oauth" {
  description = "Flujos OAuth aprobados para el cliente."
  type        = list(string)
}

variable "alcances_oauth" {
  description = "Alcances OAuth aprobados para el cliente."
  type        = list(string)
}

variable "proveedores_identidad" {
  description = "Proveedores de identidad aprobados para el cliente."
  type        = list(string)
}

variable "urls_callback" {
  description = "URLs de callback aprobadas para el cliente Cognito."
  type        = list(string)
}

variable "urls_cierre_sesion" {
  description = "URLs de cierre de sesión aprobadas para el cliente Cognito."
  type        = list(string)
}

variable "validez_token_acceso" {
  description = "Validez aprobada del token de acceso."
  type        = number
}

variable "validez_token_id" {
  description = "Validez aprobada del token de identidad."
  type        = number
}

variable "validez_token_actualizacion" {
  description = "Validez aprobada del token de actualización."
  type        = number
}

variable "unidad_token_acceso" {
  description = "Unidad aprobada para la validez del token de acceso."
  type        = string
}

variable "unidad_token_id" {
  description = "Unidad aprobada para la validez del token de identidad."
  type        = string
}

variable "unidad_token_actualizacion" {
  description = "Unidad aprobada para la validez del token de actualización."
  type        = string
}
