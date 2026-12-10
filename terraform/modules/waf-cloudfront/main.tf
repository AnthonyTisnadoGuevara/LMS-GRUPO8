resource "aws_wafv2_web_acl" "frontend" {
  name  = var.nombre_acl
  scope = "CLOUDFRONT"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = var.grupos_reglas_administradas

    content {
      name     = rule.value.nombre
      priority = rule.value.prioridad

      override_action {
        dynamic "count" {
          for_each = rule.value.solo_contar ? [true] : []
          content {}
        }
        dynamic "none" {
          for_each = rule.value.solo_contar ? [] : [true]
          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.nombre_grupo
          vendor_name = rule.value.proveedor
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.nombre_acl}-${rule.value.nombre}"
        sampled_requests_enabled   = true
      }
    }
  }

  rule {
    name     = "limite-solicitudes-ip"
    priority = var.prioridad_limite_solicitudes

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.solicitudes_maximas_por_ip
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.nombre_acl}-limite-solicitudes"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = var.nombre_acl
    sampled_requests_enabled   = true
  }

  tags = {
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}
