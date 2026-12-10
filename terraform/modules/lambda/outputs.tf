output "arns_funciones" { value = { for k, v in aws_lambda_function.this : k => v.arn } }
output "nombres_funciones" { value = { for k, v in aws_lambda_function.this : k => v.function_name } }
