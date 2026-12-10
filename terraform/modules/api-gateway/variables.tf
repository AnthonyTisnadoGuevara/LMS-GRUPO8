variable "nombre_proyecto" {
  description = "Nombre del proyecto usado en los identificadores y etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenece la API."
  type        = string
}

variable "id_vpc" {
  description = "Identificador de la VPC del VPC Link."
  type        = string
}

variable "ids_subredes_privadas_aplicaciones" {
  description = "Subredes privadas de aplicaciones donde se desplegarán las interfaces de red del VPC Link."
  type        = list(string)

  validation {
    condition     = length(var.ids_subredes_privadas_aplicaciones) == 2 && length(distinct(var.ids_subredes_privadas_aplicaciones)) == 2
    error_message = "El VPC Link debe usar las dos subredes privadas de aplicaciones."
  }
}

variable "id_grupo_balanceador" {
  description = "Security Group del ALB HTTPS al que se restringirá el VPC Link."
  type        = string
}

variable "arn_listener_https_alb" {
  description = "ARN del listener HTTPS del ALB usado como destino de integración privada."
  type        = string
}

variable "nombre_servidor_tls_alb" {
  description = "Nombre DNS del certificado TLS del ALB que API Gateway debe verificar."
  type        = string
}

variable "emisor_jwt_cognito" {
  description = "Issuer JWT del User Pool Cognito."
  type        = string
}

variable "audiencia_jwt_cognito" {
  description = "ID del cliente Cognito aceptado como audiencia JWT."
  type        = string
}

variable "clave_ruta" {
  description = "Clave de ruta aprobada para enviar solicitudes al backend."
  type        = string
}

variable "nombre_etapa" {
  description = "Nombre aprobado de la etapa de API Gateway."
  type        = string
}
