provider "aws" {
  region = var.aws_region
}

data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

locals {
  s3_targets = flatten([
    for bucket_key, bucket in var.notificaciones_s3 : [
      for target_key, target in bucket.destinos : {
        key        = "${bucket_key}-${target_key}"
        funcion    = target.funcion
        arn_bucket = bucket.arn_bucket
        prefijo    = target.prefijo
      }
    ]
  ])

  permisos_por_funcion = {
    for nombre, funcion in var.funciones : nombre => concat(
      [
        {
          Effect = "Allow"
          Action = ["logs:CreateLogStream", "logs:PutLogEvents"]
          Resource = [
            "arn:${data.aws_partition.current.partition}:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${nombre}:*"
          ]
        }
      ],
      [for destino in local.s3_targets : {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["${destino.arn_bucket}/${coalesce(destino.prefijo, "")}*"]
      } if destino.funcion == nombre],
      funcion.sns_topic_arn == null ? [] : [{
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = [funcion.sns_topic_arn]
      }],
      funcion.stream_kinesis == null ? [] : [{
        Effect   = "Allow"
        Action   = ["kinesisvideo:DescribeStream"]
        Resource = [funcion.stream_kinesis.arn]
      }]
    )
  }

  funciones_modulo = {
    for nombre, funcion in var.funciones : nombre => {
      arn_rol_ejecucion = aws_iam_role.ejecucion[nombre].arn
      archivo_local     = funcion.archivo_local
      runtime           = funcion.runtime
      handler           = funcion.handler
      timeout           = funcion.timeout
      memoria           = funcion.memoria
      publicar          = funcion.publicar
      arquitecturas     = funcion.arquitecturas
      variables_entorno = merge(
        funcion.variables_entorno,
        funcion.sns_topic_arn == null ? {} : { SNS_TOPIC_ARN = funcion.sns_topic_arn },
        funcion.stream_kinesis == null ? {} : { KINESIS_VIDEO_STREAM_NAME = funcion.stream_kinesis.nombre }
      )
    }
  }

  permisos_eventbridge = {
    for nombre, regla in var.programaciones_eventbridge : nombre => {
      funcion   = regla.funcion
      arn_regla = aws_cloudwatch_event_rule.programada[nombre].arn
    }
  }
}

resource "aws_cloudwatch_log_group" "lambda" {
  for_each          = var.funciones
  name              = "/aws/lambda/${each.key}"
  retention_in_days = var.retencion_logs_dias
  kms_key_id        = var.clave_kms_logs_arn
  skip_destroy      = var.proteger_logs
  tags              = var.etiquetas
}

resource "aws_iam_role" "ejecucion" {
  for_each = var.funciones
  name     = "${each.key}-execution"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = var.etiquetas
}

resource "aws_iam_role_policy" "ejecucion" {
  for_each = var.funciones
  name     = "${each.key}-least-privilege"
  role     = aws_iam_role.ejecucion[each.key].id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = local.permisos_por_funcion[each.key]
  })
}

module "lambda" {
  source               = "../../modules/lambda"
  funciones            = local.funciones_modulo
  etiquetas            = var.etiquetas
  permisos_eventbridge = local.permisos_eventbridge
  depends_on           = [aws_iam_role_policy.ejecucion, aws_cloudwatch_log_group.lambda]
}

resource "aws_lambda_permission" "s3" {
  for_each      = { for destino in local.s3_targets : destino.key => destino }
  statement_id  = "S3-${substr(sha1(each.key), 0, 16)}"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.nombres_funciones[each.value.funcion]
  principal     = "s3.amazonaws.com"
  source_arn    = each.value.arn_bucket
}

resource "aws_s3_bucket_notification" "lambda" {
  for_each = var.notificaciones_s3
  bucket   = each.value.nombre_bucket

  dynamic "lambda_function" {
    for_each = each.value.destinos
    content {
      lambda_function_arn = module.lambda.arns_funciones[lambda_function.value.funcion]
      events              = lambda_function.value.eventos
      filter_prefix       = lambda_function.value.prefijo
      filter_suffix       = lambda_function.value.sufijo
    }
  }

  depends_on = [aws_lambda_permission.s3]
}

resource "aws_cloudwatch_event_rule" "programada" {
  for_each            = var.programaciones_eventbridge
  name                = each.key
  description         = each.value.descripcion
  schedule_expression = each.value.expresion
  state               = each.value.habilitada ? "ENABLED" : "DISABLED"
  tags                = var.etiquetas
}

resource "aws_cloudwatch_event_target" "programada" {
  for_each   = var.programaciones_eventbridge
  rule       = aws_cloudwatch_event_rule.programada[each.key].name
  target_id  = each.key
  arn        = module.lambda.arns_funciones[each.value.funcion]
  depends_on = [module.lambda, aws_lambda_permission.eventbridge]
}

resource "aws_lambda_permission" "eventbridge" {
  for_each      = var.programaciones_eventbridge
  statement_id  = "EventBridge-${substr(sha1(each.key), 0, 16)}"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.nombres_funciones[each.value.funcion]
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.programada[each.key].arn
}
