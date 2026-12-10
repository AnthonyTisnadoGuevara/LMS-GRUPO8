resource "aws_lambda_function" "this" {
  for_each         = var.funciones
  function_name    = each.key
  role             = each.value.arn_rol_ejecucion
  s3_bucket        = each.value.bucket_paquete
  s3_key           = each.value.clave_paquete
  s3_object_version = each.value.version_paquete
  runtime          = each.value.runtime
  handler          = each.value.handler
  timeout          = each.value.timeout
  memory_size      = each.value.memoria
  publish          = each.value.publicar
  architectures    = each.value.arquitecturas
  environment { variables = each.value.variables_entorno }
  tags = var.etiquetas
}

resource "aws_lambda_permission" "eventbridge" {
  for_each      = var.permisos_eventbridge
  statement_id  = each.key
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.value.funcion].function_name
  principal     = "events.amazonaws.com"
  source_arn    = each.value.arn_regla
}
