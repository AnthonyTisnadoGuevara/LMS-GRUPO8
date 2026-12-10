variable "flujos" {
  type = map(object({ retencion_horas = number, nombre_dispositivo = optional(string), tipo_media = optional(string), id_clave_kms = optional(string) }))
}
variable "etiquetas" {
  type    = map(string)
  default = {}
}
