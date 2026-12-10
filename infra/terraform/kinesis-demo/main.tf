locals {
  stream_name = "lms-kinesis-${var.environment}"
  stream_arn  = "arn:aws:kinesisvideo:${var.aws_region}:${var.aws_account_id}:stream/${local.stream_name}/*"
}

resource "aws_kinesis_video_stream" "demo" {
  name                    = local.stream_name
  data_retention_in_hours = 0

  tags = {
    Name = local.stream_name
  }
}

resource "aws_iam_policy" "producer" {
  name        = "LMSKinesisDemoProducer-${var.environment}"
  description = "Permisos mínimos para publicar video en el stream Kinesis Video de demostración."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "PublicarEnStreamDemo"
        Effect   = "Allow"
        Action   = ["kinesisvideo:DescribeStream", "kinesisvideo:GetDataEndpoint", "kinesisvideo:PutMedia"]
        Resource = local.stream_arn
      }
    ]
  })
}

resource "aws_iam_policy" "viewer" {
  name        = "LMSKinesisDemoViewer-${var.environment}"
  description = "Permisos mínimos para consultar el stream Kinesis Video de demostración."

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
        Resource = local.stream_arn
      }
    ]
  })
}
