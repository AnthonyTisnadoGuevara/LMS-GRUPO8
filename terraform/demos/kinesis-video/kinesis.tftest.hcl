mock_provider "aws" {
  mock_resource "aws_kinesis_video_stream" {
    defaults = {
      arn  = "arn:aws:kinesisvideo:us-east-1:123456789012:stream/stream-demo/1234567890123"
      name = "stream-demo"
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
    condition     = strcontains(aws_iam_policy.productor_kinesis_demo.policy, "kinesisvideo:PutMedia") && strcontains(aws_iam_policy.productor_kinesis_demo.policy, output.arn_stream) && strcontains(aws_iam_policy.lector_kinesis_demo.policy, "kinesisvideo:GetMedia") && strcontains(aws_iam_policy.lector_kinesis_demo.policy, output.arn_stream)
    error_message = "Las politicas de demo deben usar acciones distintas y el ARN del stream configurado."
  }

  assert {
    condition     = output.arn_stream == "arn:aws:kinesisvideo:us-east-1:123456789012:stream/stream-demo/1234567890123"
    error_message = "El output debe mostrar el ARN del stream de demostración."
  }
}
