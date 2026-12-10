variable "nombre_bucket" {
  description = "Nombre globalmente único aprobado para el bucket privado del frontend."
  type        = string
}

variable "nombre_proyecto" {
  description = "Nombre del proyecto utilizado en las etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenece el bucket."
  type        = string
}
