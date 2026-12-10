resource "aws_cloudwatch_event_bus" "this" {
  name = var.nombre_bus
  tags = var.etiquetas
}

resource "aws_cloudwatch_event_rule" "this" {
  for_each            = var.reglas
  name                = each.key
  event_bus_name      = aws_cloudwatch_event_bus.this.name
  description         = each.value.descripcion
  event_pattern       = each.value.patron_evento
  schedule_expression = each.value.expresion_programacion
  state               = each.value.habilitada ? "ENABLED" : "DISABLED"
}

resource "aws_cloudwatch_event_target" "this" {
  for_each       = var.destinos
  event_bus_name = aws_cloudwatch_event_bus.this.name
  rule           = each.value.regla
  target_id      = each.key
  arn            = each.value.arn_destino
  role_arn       = each.value.arn_rol
}
