locals {
  registros = {
    for registro in setproduct(var.nombres_registro, var.tipos_registro) :
    "${registro[0]}-${registro[1]}" => {
      nombre = registro[0]
      tipo   = registro[1]
    }
  }
}

resource "aws_route53_record" "frontend" {
  for_each = local.registros

  zone_id = var.id_zona_hospedada
  name    = each.value.nombre
  type    = each.value.tipo

  alias {
    name                   = var.dominio_cloudfront
    zone_id                = var.id_zona_alias_cloudfront
    evaluate_target_health = false
  }
}
