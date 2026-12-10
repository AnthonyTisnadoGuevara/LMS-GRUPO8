variable "aws_region" {
  description = "Región aprobada del entorno Lambda."
  type        = string
}

variable "retencion_logs_dias" {
  description = "Retención aprobada para grupos de logs de Lambda."
  type        = number
  validation {
    condition     = var.retencion_logs_dias >= 1 && var.retencion_logs_dias <= 3653
    error_message = "La retención debe estar entre 1 y el máximo admitido por CloudWatch Logs (3653 días)."
  }
}

variable "proteger_logs" {
  description = "Evita que Terraform elimine los grupos de logs durante su destrucción."
  type        = bool
}

variable "clave_kms_logs_arn" {
  description = "ARN de una clave KMS aprobada para cifrar los grupos de logs; null usa cifrado administrado por CloudWatch Logs."
  type        = string
  default     = null
}

variable "etiquetas" {
  type    = map(string)
  default = {}
}

variable "funciones" {
  description = "Configuración de artefactos, handlers, recursos SNS o Kinesis Video y parámetros de ejecución por función."
  type = map(object({
    archivo_local     = string
    runtime           = string
    handler           = string
    timeout           = number
    memoria           = number
    publicar          = bool
    arquitecturas     = list(string)
    variables_entorno = optional(map(string), {})
    sns_topic_arn     = optional(string)
    stream_kinesis = optional(object({
      nombre = string
      arn    = string
    }))
  }))
  default = {}
}

variable "notificaciones_s3" {
  description = "Notificaciones opcionales para buckets ya existentes; Terraform gestionará el conjunto de notificaciones de cada bucket indicado."
  type = map(object({
    nombre_bucket = string
    arn_bucket    = string
    destinos = map(object({
      funcion = string
      eventos = list(string)
      prefijo = optional(string)
      sufijo  = optional(string)
    }))
  }))
  default = {}
  validation {
    condition = alltrue([
      for bucket in values(var.notificaciones_s3) : alltrue([for target in values(bucket.destinos) : contains(keys(var.funciones), target.funcion)])
    ])
    error_message = "Cada notificación S3 debe apuntar a una función declarada."
  }
}

variable "programaciones_eventbridge" {
  description = "Reglas de programación opcionales sobre el bus predeterminado de EventBridge."
  type = map(object({
    funcion     = string
    descripcion = string
    expresion   = string
    habilitada  = bool
  }))
  default = {}
  validation {
    condition     = alltrue([for rule in values(var.programaciones_eventbridge) : contains(keys(var.funciones), rule.funcion)])
    error_message = "Cada regla EventBridge debe apuntar a una función declarada."
  }
}
