variable "nombre_bus" { type = string }
variable "reglas" {
  type = map(object({ descripcion = string, patron_evento = optional(string), expresion_programacion = optional(string), habilitada = bool }))
  validation {
    condition     = alltrue([for r in values(var.reglas) : (r.patron_evento != null) != (r.expresion_programacion != null)])
    error_message = "Cada regla requiere exactamente un patrón de evento o una expresión de programación."
  }
}
variable "destinos" {
  type    = map(object({ regla = string, arn_destino = string, arn_rol = optional(string) }))
  default = {}
}
variable "etiquetas" {
  type    = map(string)
  default = {}
}
