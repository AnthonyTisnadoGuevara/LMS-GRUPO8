output "arns_flujos" { value = { for k, v in aws_kinesis_video_stream.this : k => v.arn } }
output "nombres_flujos" { value = { for k, v in aws_kinesis_video_stream.this : k => v.name } }
