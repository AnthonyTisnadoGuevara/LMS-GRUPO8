variable "nombre_vault" { type = string }
variable "nombre_plan" { type = string }
variable "nombre_regla" { type = string }
variable "nombre_seleccion" { type = string }
variable "arn_rol_backup" { type = string }
variable "arns_recursos" {
  type = set(string)
  validation {
    condition     = length(var.arns_recursos) > 0
    error_message = "AWS Backup requiere ARNs de recursos aprobados para la selección."
  }
}
variable "programacion" { type = string }
variable "ventana_inicio_minutos" { type = number }
variable "ventana_completado_minutos" { type = number }
variable "backup_continuo" { type = bool }
variable "retencion_dias" { type = number }
variable "arn_clave_kms" {
  type    = string
  default = null
}
variable "etiquetas" {
  type    = map(string)
  default = {}
}
