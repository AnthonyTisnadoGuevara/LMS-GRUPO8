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
  description = "Lista obligatoria de bloques IPv4 institucionales o del laboratorio autorizados para acceder al balanceador mediante HTTPS."
  type        = list(string)

  validation {
    condition = length(var.cidr_entrada_https) > 0 && alltrue([
      for cidr in var.cidr_entrada_https :
      can(cidrnetmask(cidr)) && cidr != "0.0.0.0/0" && try(cidrhost(cidr, 0) == split("/", cidr)[0], false)
    ])
    error_message = "Indique al menos un CIDR IPv4 autorizado y alineado; no se admite el rango IPv4 universal."
  }
}

variable "puerto_postgresql" {
  description = "Puerto autorizado entre la API y PostgreSQL en el Security Group de datos."
  type        = number
  default     = 5432

  validation {
    condition     = var.puerto_postgresql >= 1 && var.puerto_postgresql <= 65535 && floor(var.puerto_postgresql) == var.puerto_postgresql
    error_message = "El puerto PostgreSQL debe ser un entero entre 1 y 65535."
  }
}
