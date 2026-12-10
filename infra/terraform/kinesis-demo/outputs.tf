output "stream_name" {
  description = "Nombre del stream Kinesis Video de demostración."
  value       = aws_kinesis_video_stream.demo.name
}

output "stream_arn" {
  description = "ARN del stream Kinesis Video de demostración."
  value       = aws_kinesis_video_stream.demo.arn
}

output "producer_policy_arn" {
  description = "ARN de la política acotada para publicar video; no está adjunta a ningún principal."
  value       = aws_iam_policy.producer.arn
}

output "viewer_policy_arn" {
  description = "ARN de la política acotada para consultar el stream; no está adjunta a ningún principal."
  value       = aws_iam_policy.viewer.arn
}
