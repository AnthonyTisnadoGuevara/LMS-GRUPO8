variable "aws_region" {
  description = "Región aprobada de los servicios que se van a monitorear."
  type        = string
}

variable "prefijo_nombre" {
  description = "Prefijo aprobado para nombres de alarmas CloudWatch."
  type        = string
}

variable "grupos_logs" {
  description = "Grupos existentes o nuevos; para un grupo ya creado por Compute usar crear=false y el nombre exacto."
  type = map(object({
    nombre               = string
    crear                = bool
    retencion_dias       = optional(number)
    arn_clave_kms        = optional(string)
    proteger_eliminacion = optional(bool, true)
  }))
  default = {}
}

variable "secciones" {
  description = "Identificadores de servicios existentes; omitir o deshabilitar una sección la excluye de dashboard y alarmas."
  type = object({
    ecs           = optional(object({ habilitada = optional(bool, true), nombre_cluster = string, nombre_servicio = string }))
    alb           = optional(object({ habilitada = optional(bool, true), sufijo_load_balancer = string, sufijo_target_group = string }))
    aurora        = optional(object({ habilitada = optional(bool, true), identificadores_instancias = set(string) }))
    kinesis_video = optional(object({ habilitada = optional(bool, true), nombre_stream = string }))
  })
  default = {}
}

variable "nombre_dashboard" {
  description = "Nombre aprobado del dashboard; null deshabilita su creación."
  type        = string
  default     = null
}

variable "periodo_dashboard_segundos" {
  description = "Período de agregación para las métricas del dashboard."
  type        = number
  default     = 300
}

variable "alarmas" {
  description = "Umbral, comparador, período y evaluaciones por alarma; omitir una clave la deshabilita."
  type = map(object({
    umbral                = number
    periodo_segundos      = number
    evaluaciones          = number
    comparador            = string
    puntos_alarma         = optional(number)
    tratamiento_sin_datos = optional(string, "missing")
  }))
  default = {}
}

variable "arn_topic_sns" {
  description = "ARN de un tópico SNS existente; opcional y sin crear suscripciones."
  type        = string
  default     = null
}
