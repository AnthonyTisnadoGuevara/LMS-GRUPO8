variable "nombre_proyecto" {
  description = "Nombre del proyecto usado en los identificadores y etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenece la distribución."
  type        = string
}

variable "id_bucket" {
  description = "Identificador del bucket privado del frontend."
  type        = string
}

variable "arn_bucket" {
  description = "ARN del bucket privado del frontend."
  type        = string
}

variable "dominio_bucket" {
  description = "Dominio REST regional del bucket S3."
  type        = string
}

variable "dominios" {
  description = "Nombres DNS aprobados que se asociarán con CloudFront."
  type        = list(string)
}

variable "arn_certificado_acm" {
  description = "ARN del certificado ACM aprobado y emitido en us-east-1 para CloudFront."
  type        = string
}

variable "arn_web_acl" {
  description = "ARN de la Web ACL global asociada con la distribución."
  type        = string
}

variable "clase_precio" {
  description = "Clase de precio de CloudFront aprobada para la distribución."
  type        = string
}

variable "ttl_minimo" {
  description = "TTL mínimo aprobado para la política de caché, en segundos."
  type        = number
}

variable "ttl_predeterminado" {
  description = "TTL predeterminado aprobado para la política de caché, en segundos."
  type        = number
}

variable "ttl_maximo" {
  description = "TTL máximo aprobado para la política de caché, en segundos."
  type        = number

  validation {
    condition     = var.ttl_minimo >= 0 && var.ttl_minimo <= var.ttl_predeterminado && var.ttl_predeterminado <= var.ttl_maximo && var.ttl_maximo <= 31536000
    error_message = "Los TTL deben cumplir 0 <= mínimo <= predeterminado <= máximo <= 31536000 segundos."
  }
}
