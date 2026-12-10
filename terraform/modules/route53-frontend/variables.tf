variable "id_zona_hospedada" {
  description = "ID de la zona hospedada pública existente aprobada para el dominio del frontend."
  type        = string
}

variable "nombres_registro" {
  description = "Nombres DNS aprobados para apuntar a la distribución CloudFront."
  type        = list(string)
}

variable "tipos_registro" {
  description = "Tipos de alias DNS aprobados, por ejemplo A o AAAA."
  type        = set(string)

  validation {
    condition     = length(var.tipos_registro) > 0 && alltrue([for tipo in var.tipos_registro : contains(["A", "AAAA"], tipo)])
    error_message = "Los alias CloudFront deben usar al menos un tipo A o AAAA."
  }
}

variable "dominio_cloudfront" {
  description = "Nombre DNS de la distribución CloudFront."
  type        = string
}

variable "id_zona_alias_cloudfront" {
  description = "ID de zona hospedada de CloudFront expuesto por el módulo de distribución."
  type        = string
}
