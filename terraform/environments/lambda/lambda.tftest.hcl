mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_resource "aws_iam_role" {
    defaults = { id = "role-lambda-mock", arn = "arn:aws:iam::123456789012:role/lambda-mock" }
  }
  mock_resource "aws_iam_role_policy" {
    defaults = { id = "role-policy-mock" }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = { name = "/aws/lambda/mock", arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/lambda/mock" }
  }
  mock_resource "aws_lambda_function" {
    defaults = {
      arn           = "arn:aws:lambda:us-east-1:123456789012:function:mock"
      function_name = "mock"
      invoke_arn    = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/mock/invocations"
    }
  }
  mock_resource "aws_lambda_permission" {
    defaults = { statement_id = "permission-mock" }
  }
  mock_resource "aws_s3_bucket_notification" {
    defaults = { id = "bucket-notification-mock", bucket = "bucket-mock" }
  }
  mock_resource "aws_cloudwatch_event_rule" {
    defaults = { arn = "arn:aws:events:us-east-1:123456789012:rule/mock", name = "mock" }
  }
  mock_resource "aws_cloudwatch_event_target" {
    defaults = { id = "event-target-mock" }
  }
}

run "sin_funciones_no_crea_recursos_y_outputs_vacios" {
  command = plan
  variables {
    aws_region          = "us-east-1"
    retencion_logs_dias = 14
    proteger_logs       = false
  }
  assert {
    condition     = length(output.arns_funciones) == 0 && length(output.nombres_roles_ejecucion) == 0 && length(output.nombres_grupos_logs) == 0
    error_message = "Sin funciones configuradas, los outputs deben quedar vacíos."
  }
}

run "conecta_s3_eventbridge_sns_y_kinesis_sin_recursos_aws" {
  command = plan
  variables {
    aws_region          = "us-east-1"
    retencion_logs_dias = 14
    proteger_logs       = false
    funciones = {
      s3_processor = {
        archivo_local = "src/s3_object/handler.py"
        runtime       = "python3.12"
        handler       = "handler.handler"
        timeout       = 30
        memoria       = 128
        publicar      = false
        arquitecturas = ["x86_64"]
      }
      sns_notifier = {
        archivo_local = "src/sns_notification/handler.py"
        runtime       = "python3.12"
        handler       = "handler.handler"
        timeout       = 30
        memoria       = 128
        publicar      = false
        arquitecturas = ["x86_64"]
        sns_topic_arn = "arn:aws:sns:us-east-1:123456789012:mock-topic"
      }
      kinesis_audit = {
        archivo_local = "src/kinesis_metadata/handler.py"
        runtime       = "python3.12"
        handler       = "handler.handler"
        timeout       = 30
        memoria       = 128
        publicar      = false
        arquitecturas = ["x86_64"]
        stream_kinesis = {
          nombre = "mock-stream"
          arn    = "arn:aws:kinesisvideo:us-east-1:123456789012:stream/mock-stream/0"
        }
      }
    }
    notificaciones_s3 = {
      bucket = {
        nombre_bucket = "mock-bucket"
        arn_bucket    = "arn:aws:s3:::mock-bucket"
        destinos = {
          object_create = {
            funcion = "s3_processor"
            eventos = ["s3:ObjectCreated:*"]
            prefijo = "incoming/"
          }
        }
      }
    }
    programaciones_eventbridge = {
      kinesis_audit_schedule = {
        funcion     = "kinesis_audit"
        descripcion = "Regla simulada de auditoría Kinesis"
        expresion   = "rate(5 minutes)"
        habilitada  = true
      }
    }
  }
  assert {
    condition     = length(output.arns_funciones) == 3 && length(output.arns_reglas_eventbridge) == 1 && length(output.buckets_con_notificaciones_s3) == 1
    error_message = "La configuración simulada debe conectar funciones, disparador S3 y regla EventBridge."
  }
}
