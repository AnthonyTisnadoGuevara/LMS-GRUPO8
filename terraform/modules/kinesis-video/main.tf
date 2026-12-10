resource "aws_kinesis_video_stream" "this" {
  for_each                  = var.flujos
  name                      = each.key
  data_retention_in_hours   = each.value.retencion_horas
  device_name               = each.value.nombre_dispositivo
  media_type                = each.value.tipo_media
  kms_key_id                = each.value.id_clave_kms
  tags                      = var.etiquetas
}
