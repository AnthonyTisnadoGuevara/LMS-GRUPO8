variable "nombre_acl" {
  description = "Nombre aprobado para la Web ACL de CloudFront."
  type        = string
}

variable "nombre_proyecto" {
  description = "Nombre del proyecto utilizado en las etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenece la Web ACL."
  type        = string
}

variable "solicitudes_maximas_por_ip" {
  description = "Límite aprobado de solicitudes por IP en la ventana de cinco minutos de AWS WAF."
  type        = number

  validation {
    condition     = var.solicitudes_maximas_por_ip >= 10 && floor(var.solicitudes_maximas_por_ip) == var.solicitudes_maximas_por_ip
    error_message = "El límite de solicitudes debe ser un entero de al menos 10."
  }
}

variable "prioridad_limite_solicitudes" {
  description = "Prioridad aprobada de la regla de limitación de solicitudes."
  type        = number
}

variable "grupos_reglas_administradas" {
  description = "Grupos de reglas administradas y prioridades aprobados para la Web ACL."
  type = list(object({
    nombre       = string
    nombre_grupo = string
    proveedor    = string
    prioridad    = number
    solo_contar  = bool
  }))
}
