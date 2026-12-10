mock_provider "aws" {
  mock_resource "aws_kinesis_video_stream" {
    defaults = {
      arn  = "arn:aws:kinesisvideo:us-east-1:123456789012:stream/stream-demo/1234567890123"
      name = "stream-demo"
    }
  }
  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::123456789012:policy/LMSKinesisDemo"
    }
  }
}

run "crea_un_solo_stream_y_expone_identidad" {
  command = apply

  variables {
    aws_region      = "us-east-1"
    nombre_flujo    = "stream-demo"
    retencion_horas = 0
  }

  assert {
    condition     = output.nombre_stream == "stream-demo"
    error_message = "El output debe mostrar el nombre configurado para el stream de demostración."
  }

  assert {
    condition     = output.arn_politica_productor != "" && output.arn_politica_lector != ""
    error_message = "El demo debe exponer politicas separadas de productor y lector."
  }

  assert {
    condition     = output.arn_stream == "arn:aws:kinesisvideo:us-east-1:123456789012:stream/stream-demo/1234567890123"
    error_message = "El output debe mostrar el ARN del stream de demostración."
  }
}
