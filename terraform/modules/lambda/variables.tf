variable "funciones" {
  type = map(object({
    arn_rol_ejecucion = string
    bucket_paquete = string
    clave_paquete = string
    version_paquete = optional(string)
    runtime = string
    handler = string
    timeout = number
    memoria = number
    publicar = bool
    arquitecturas = list(string)
    variables_entorno = map(string)
  }))
}
variable "permisos_eventbridge" {
  type = map(object({ funcion = string, arn_regla = string }))
  default = {}
}
variable "etiquetas" {
  type = map(string)
  default = {}
}
