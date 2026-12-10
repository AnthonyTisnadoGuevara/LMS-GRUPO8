variable "id_vpc" {
  description = "Identificador de la VPC donde se crearán los grupos de seguridad."
  type        = string
}

variable "nombre_proyecto" {
  description = "Nombre del proyecto usado en las etiquetas de los recursos."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenecen los grupos de seguridad."
  type        = string
}

variable "cidr_entrada_https" {
  description = "Lista de bloques IPv4 autorizados para acceder al balanceador mediante HTTPS."
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = length(var.cidr_entrada_https) > 0 && alltrue([for cidr in var.cidr_entrada_https : can(cidrnetmask(cidr))])
    error_message = "Se debe indicar al menos un bloque CIDR IPv4 válido para el acceso HTTPS."
  }
}
