resource "aws_sns_topic" "this" {
  name              = var.nombre
  kms_master_key_id = var.id_clave_kms == "" ? null : var.id_clave_kms
  tags              = var.etiquetas
}

resource "aws_sns_topic_subscription" "this" {
  for_each  = var.suscripciones
  topic_arn = aws_sns_topic.this.arn
  protocol  = each.value.protocolo
  endpoint  = each.value.endpoint
}
