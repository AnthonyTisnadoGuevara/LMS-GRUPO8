variable "aws_region" {
  description = "Región AWS donde se crea el stream de demostración."
  type        = string

  validation {
    condition     = can(regex("^[a-z]{2}(-gov)?-[a-z]+-[0-9]+$", var.aws_region))
    error_message = "aws_region debe tener un formato de región AWS, por ejemplo us-east-1."
  }
}

variable "aws_account_id" {
  description = "ID de 12 dígitos de la cuenta AWS de destino."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id debe contener exactamente 12 dígitos."
  }
}

variable "environment" {
  description = "Ambiente aislado para la demostración temporal."
  type        = string
  default     = "demo"

  validation {
    condition     = var.environment == "demo"
    error_message = "Este módulo solo admite el ambiente temporal demo."
  }
}
