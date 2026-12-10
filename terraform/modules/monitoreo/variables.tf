variable "aws_region" {
  description = "Región en la que están las métricas y los recursos de monitoreo."
  type        = string
}

variable "prefijo_nombre" {
  description = "Prefijo aprobado para los nombres del dashboard y las alarmas."
  type        = string

  validation {
    condition     = length(trimspace(var.prefijo_nombre)) > 0
    error_message = "El prefijo de nombres no puede estar vacío."
  }
}

variable "grupos_logs" {
  description = "Grupos de logs que se crearán o referenciarán explícitamente; crear=false evita duplicar un grupo existente."
  type = map(object({
    nombre               = string
    crear                = bool
    retencion_dias       = optional(number)
    arn_clave_kms        = optional(string)
    proteger_eliminacion = optional(bool, true)
  }))
  default = {}

  validation {
    condition = alltrue([
      for grupo in values(var.grupos_logs) :
      length(trimspace(grupo.nombre)) > 0 &&
      (!grupo.crear || (grupo.retencion_dias != null && contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], grupo.retencion_dias)))
    ])
    error_message = "Cada grupo nuevo requiere un período de retención de CloudWatch Logs admitido."
  }
}

variable "secciones" {
  description = "Secciones existentes que se mostrarán; una sección null o habilitada=false queda fuera del dashboard y sus alarmas."
  type = object({
    ecs = optional(object({
      habilitada      = optional(bool, true)
      nombre_cluster  = string
      nombre_servicio = string
    }))
    alb = optional(object({
      habilitada           = optional(bool, true)
      sufijo_load_balancer = string
      sufijo_target_group  = string
    }))
    aurora = optional(object({
      habilitada                 = optional(bool, true)
      identificadores_instancias = set(string)
    }))
    kinesis_video = optional(object({
      habilitada    = optional(bool, true)
      nombre_stream = string
    }))
  })
  default = {}

  validation {
    condition = (
      try(!var.secciones.aurora.habilitada || length(var.secciones.aurora.identificadores_instancias) > 0, true) &&
      try(!var.secciones.ecs.habilitada || (length(var.secciones.ecs.nombre_cluster) > 0 && length(var.secciones.ecs.nombre_servicio) > 0), true) &&
      try(!var.secciones.alb.habilitada || (startswith(var.secciones.alb.sufijo_load_balancer, "app/") && startswith(var.secciones.alb.sufijo_target_group, "targetgroup/")), true) &&
      try(!var.secciones.kinesis_video.habilitada || length(var.secciones.kinesis_video.nombre_stream) > 0, true)
    )
    error_message = "Las secciones habilitadas requieren identificadores existentes; para ALB use los sufijos app/... y targetgroup/... de sus ARN."
  }
}

variable "nombre_dashboard" {
  description = "Nombre aprobado del dashboard; null deshabilita su creación."
  type        = string
  default     = null
}

variable "periodo_dashboard_segundos" {
  description = "Período de agregación de widgets CloudWatch en segundos."
  type        = number
  default     = 300

  validation {
    condition     = var.periodo_dashboard_segundos >= 60 && floor(var.periodo_dashboard_segundos) == var.periodo_dashboard_segundos
    error_message = "El período del dashboard debe ser un entero de al menos 60 segundos."
  }
}

variable "alarmas" {
  description = "Alarmas habilitadas por clave; omitir una clave desactiva esa alarma."
  type = map(object({
    umbral                = number
    periodo_segundos      = number
    evaluaciones          = number
    comparador            = string
    puntos_alarma         = optional(number)
    tratamiento_sin_datos = optional(string, "missing")
  }))
  default = {}

  validation {
    condition = alltrue([
      for nombre, alarma in var.alarmas :
      contains(["ecs_cpu", "ecs_memoria", "alb_5xx", "alb_tiempo_respuesta", "alb_destinos_saludables", "aurora_cpu", "aurora_conexiones", "aurora_memoria_libre"], nombre) &&
      alarma.periodo_segundos > 0 && floor(alarma.periodo_segundos) == alarma.periodo_segundos &&
      alarma.evaluaciones > 0 && floor(alarma.evaluaciones) == alarma.evaluaciones &&
      contains(["GreaterThanOrEqualToThreshold", "GreaterThanThreshold", "LessThanThreshold", "LessThanOrEqualToThreshold"], alarma.comparador) &&
      contains(["breaching", "notBreaching", "ignore", "missing"], alarma.tratamiento_sin_datos) &&
      (alarma.puntos_alarma == null || (alarma.puntos_alarma > 0 && floor(alarma.puntos_alarma) == alarma.puntos_alarma && alarma.puntos_alarma <= alarma.evaluaciones))
    ])
    error_message = "Las alarmas deben usar claves admitidas, período/evaluaciones enteros positivos y un comparador CloudWatch válido."
  }

  validation {
    condition = alltrue([
      for nombre in keys(var.alarmas) :
      (startswith(nombre, "ecs_") && try(var.secciones.ecs.habilitada, false)) ||
      (startswith(nombre, "alb_") && try(var.secciones.alb.habilitada, false)) ||
      (startswith(nombre, "aurora_") && try(var.secciones.aurora.habilitada, false))
    ])
    error_message = "Solo se pueden configurar alarmas de secciones existentes y habilitadas."
  }
}

variable "arn_topic_sns" {
  description = "ARN opcional de un tópico SNS existente para acciones de alarmas; este módulo no crea tópicos ni suscripciones."
  type        = string
  default     = null
}
