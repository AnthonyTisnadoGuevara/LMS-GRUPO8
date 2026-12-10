mock_provider "aws" {}

variables {
  aws_region     = "us-east-1"
  aws_account_id = "123456789012"
  environment    = "demo"
}

run "creates_only_the_minimal_demo_resources" {
  command = plan

  assert {
    condition     = aws_kinesis_video_stream.demo.name == "lms-kinesis-demo"
    error_message = "El stream debe tener un nombre explícito del ambiente demo."
  }

  assert {
    condition     = aws_kinesis_video_stream.demo.data_retention_in_hours == 0
    error_message = "La demostración debe desactivar la retención de video."
  }

  assert {
    condition     = length(aws_iam_policy.producer.policy) > 0 && length(aws_iam_policy.viewer.policy) > 0
    error_message = "Deben prepararse políticas separadas para productor y lector."
  }

  assert {
    condition     = strcontains(aws_iam_policy.producer.policy, "kinesisvideo:PutMedia") && !strcontains(aws_iam_policy.viewer.policy, "kinesisvideo:PutMedia")
    error_message = "Solo la política productor debe permitir publicar video."
  }

  assert {
    condition     = strcontains(aws_iam_policy.producer.policy, "arn:aws:kinesisvideo:us-east-1:123456789012:stream/lms-kinesis-demo/*")
    error_message = "La política productor debe limitarse al stream y cuenta del ambiente demo."
  }
}
