variable "nombre" { type = string }
variable "id_clave_kms" {
  type        = string
  description = "Clave KMS aprobada; cadena vacía usa el cifrado administrado predeterminado de SNS."
  default     = ""
}
variable "suscripciones" {
  type    = map(object({ protocolo = string, endpoint = string }))
  default = {}
}
variable "etiquetas" {
  type    = map(string)
  default = {}
}
