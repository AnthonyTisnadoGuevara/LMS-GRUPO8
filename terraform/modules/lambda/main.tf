resource "aws_lambda_function" "this" {
  for_each          = var.funciones
  function_name     = each.key
  role              = each.value.arn_rol_ejecucion
  filename          = each.value.archivo_local
  source_code_hash  = each.value.archivo_local == null ? null : filebase64sha256(each.value.archivo_local)
  s3_bucket         = each.value.archivo_local == null ? each.value.bucket_paquete : null
  s3_key            = each.value.archivo_local == null ? each.value.clave_paquete : null
  s3_object_version = each.value.archivo_local == null ? each.value.version_paquete : null
  runtime           = each.value.runtime
  handler           = each.value.handler
  timeout           = each.value.timeout
  memory_size       = each.value.memoria
  publish           = each.value.publicar
  architectures     = each.value.arquitecturas
  environment { variables = each.value.variables_entorno }
  tags = var.etiquetas

  lifecycle {
    precondition {
      condition = (
        (each.value.archivo_local != null && each.value.bucket_paquete == null && each.value.clave_paquete == null) ||
        (each.value.archivo_local == null && each.value.bucket_paquete != null && each.value.clave_paquete != null)
      )
      error_message = "Cada función debe usar un ZIP local o un artefacto S3 (bucket y clave), pero no ambos."
    }
  }
}

resource "aws_lambda_permission" "eventbridge" {
  for_each      = var.permisos_eventbridge
  statement_id  = each.key
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.value.funcion].function_name
  principal     = "events.amazonaws.com"
  source_arn    = each.value.arn_regla
}
