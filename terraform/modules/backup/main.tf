resource "aws_backup_vault" "this" {
  name        = var.nombre_vault
  kms_key_arn = var.arn_clave_kms
  tags        = var.etiquetas
}

resource "aws_backup_plan" "this" {
  name = var.nombre_plan
  rule {
    rule_name                = var.nombre_regla
    target_vault_name        = aws_backup_vault.this.name
    schedule                 = var.programacion
    start_window             = var.ventana_inicio_minutos
    completion_window        = var.ventana_completado_minutos
    enable_continuous_backup = var.backup_continuo
    lifecycle {
      delete_after = var.retencion_dias
    }
  }
  tags = var.etiquetas
}

resource "aws_backup_selection" "this" {
  name         = var.nombre_seleccion
  plan_id      = aws_backup_plan.this.id
  iam_role_arn = var.arn_rol_backup
  resources    = var.arns_recursos
}
