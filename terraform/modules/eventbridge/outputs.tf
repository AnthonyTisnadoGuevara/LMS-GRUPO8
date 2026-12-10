output "nombre_bus" { value = aws_cloudwatch_event_bus.this.name }
output "arn_bus" { value = aws_cloudwatch_event_bus.this.arn }
output "arns_reglas" { value = { for k, v in aws_cloudwatch_event_rule.this : k => v.arn } }
