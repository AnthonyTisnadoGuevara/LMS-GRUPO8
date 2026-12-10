variable "aws_region" {
  description = "Región AWS aprobada donde se creará el stream de demostración."
  type        = string
}

variable "nombre_flujo" {
  description = "Nombre único del stream Kinesis Video dentro de la cuenta y región."
  type        = string
}

variable "retencion_horas" {
  description = "Retención aprobada de video en horas; cero desactiva la retención de medios archivados."
  type        = number

  validation {
    condition     = var.retencion_horas >= 0 && floor(var.retencion_horas) == var.retencion_horas
    error_message = "La retención debe ser un entero de horas igual o mayor que cero."
  }
}

variable "nombre_dispositivo" {
  description = "Nombre opcional del dispositivo asociado al stream."
  type        = string
  default     = null
}

variable "tipo_media" {
  description = "Tipo MIME opcional del medio que eventualmente se transmitirá manualmente."
  type        = string
  default     = null
}

variable "id_clave_kms" {
  description = "ID o ARN opcional de una clave KMS aprobada para cifrado del stream."
  type        = string
  default     = null
}
