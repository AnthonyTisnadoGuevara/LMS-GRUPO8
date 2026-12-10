provider "aws" {
  region = var.aws_region
}

module "kinesis_demo" {
  source = "../../modules/kinesis-video"

  flujos = {
    (var.nombre_flujo) = {
      retencion_horas    = var.retencion_horas
      nombre_dispositivo = var.nombre_dispositivo
      tipo_media         = var.tipo_media
      id_clave_kms       = var.id_clave_kms
    }
  }

  etiquetas = {
    Proyecto   = "LMS-GRUPO8"
    Entorno    = "demostracion"
    Gestionado = "Terraform"
    Proposito  = "KinesisVideoDemo"
  }
}

locals {
  arn_stream_kinesis_demo = module.kinesis_demo.arns_flujos[var.nombre_flujo]
}

resource "aws_iam_policy" "productor_kinesis_demo" {
  name        = "LMSKinesisDemoProducer"
  description = "Permite publicar medios unicamente en el stream Kinesis Video de demostracion."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "PublicarEnStreamDemo"
        Effect   = "Allow"
        Action   = ["kinesisvideo:DescribeStream", "kinesisvideo:GetDataEndpoint", "kinesisvideo:PutMedia"]
        Resource = local.arn_stream_kinesis_demo
      }
    ]
  })
}

resource "aws_iam_policy" "lector_kinesis_demo" {
  name        = "LMSKinesisDemoViewer"
  description = "Permite consultar medios unicamente en el stream Kinesis Video de demostracion."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ConsultarStreamDemo"
        Effect = "Allow"
        Action = [
          "kinesisvideo:DescribeStream",
          "kinesisvideo:GetDataEndpoint",
          "kinesisvideo:GetHLSStreamingSessionURL",
          "kinesisvideo:GetDASHStreamingSessionURL",
          "kinesisvideo:GetMedia",
          "kinesisvideo:GetMediaForFragmentList",
          "kinesisvideo:ListFragments"
        ]
        Resource = local.arn_stream_kinesis_demo
      }
    ]
  })
}
