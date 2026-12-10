locals {
  grupos_logs_nuevos = {
    for clave, grupo in var.grupos_logs : clave => grupo if grupo.crear
  }
  grupos_logs_existentes = {
    for clave, grupo in var.grupos_logs : clave => grupo if !grupo.crear
  }

  ecs_habilitado     = try(var.secciones.ecs.habilitada, false) && var.secciones.ecs != null
  alb_habilitado     = try(var.secciones.alb.habilitada, false) && var.secciones.alb != null
  aurora_habilitada  = try(var.secciones.aurora.habilitada, false) && var.secciones.aurora != null
  kinesis_habilitado = try(var.secciones.kinesis_video.habilitada, false) && var.secciones.kinesis_video != null

  widgets_ecs = local.ecs_habilitado ? [{
    titulo      = "ECS Fargate - CPU y memoria"
    estadistica = "Average"
    metricas = [
      ["AWS/ECS", "CPUUtilization", "ClusterName", var.secciones.ecs.nombre_cluster, "ServiceName", var.secciones.ecs.nombre_servicio],
      ["AWS/ECS", "MemoryUtilization", "ClusterName", var.secciones.ecs.nombre_cluster, "ServiceName", var.secciones.ecs.nombre_servicio]
    ]
  }] : []

  widgets_alb = local.alb_habilitado ? [
    {
      titulo      = "ALB - Solicitudes"
      estadistica = "Sum"
      metricas    = [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.secciones.alb.sufijo_load_balancer]]
    },
    {
      titulo      = "ALB - Errores HTTP 5XX"
      estadistica = "Sum"
      metricas    = [["AWS/ApplicationELB", "HTTPCode_ELB_5XX_Count", "LoadBalancer", var.secciones.alb.sufijo_load_balancer]]
    },
    {
      titulo      = "ALB - Tiempo de respuesta del destino"
      estadistica = "Average"
      metricas    = [["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.secciones.alb.sufijo_load_balancer, "TargetGroup", var.secciones.alb.sufijo_target_group]]
    },
    {
      titulo      = "ALB - Destinos saludables"
      estadistica = "Minimum"
      metricas    = [["AWS/ApplicationELB", "HealthyHostCount", "LoadBalancer", var.secciones.alb.sufijo_load_balancer, "TargetGroup", var.secciones.alb.sufijo_target_group]]
    }
  ] : []

  widgets_aurora = local.aurora_habilitada ? flatten([
    for instancia in sort(tolist(var.secciones.aurora.identificadores_instancias)) : [
      {
        titulo      = "Aurora - CPU - ${instancia}"
        estadistica = "Average"
        metricas    = [["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", instancia]]
      },
      {
        titulo      = "Aurora - Conexiones - ${instancia}"
        estadistica = "Maximum"
        metricas    = [["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", instancia]]
      },
      {
        titulo      = "Aurora - Memoria disponible - ${instancia}"
        estadistica = "Minimum"
        metricas    = [["AWS/RDS", "FreeableMemory", "DBInstanceIdentifier", instancia]]
      }
    ]
  ]) : []

  widgets_kinesis = local.kinesis_habilitado ? [
    {
      titulo      = "Kinesis Video - Ingestión"
      estadistica = "Sum"
      metricas = [
        ["AWS/KinesisVideo", "PutMedia.IncomingBytes", "StreamName", var.secciones.kinesis_video.nombre_stream],
        ["AWS/KinesisVideo", "PutMedia.IncomingFragments", "StreamName", var.secciones.kinesis_video.nombre_stream]
      ]
    },
    {
      titulo      = "Kinesis Video - Errores de ingestión"
      estadistica = "Sum"
      metricas = [
        ["AWS/KinesisVideo", "PutMedia.ConnectionErrors", "StreamName", var.secciones.kinesis_video.nombre_stream],
        ["AWS/KinesisVideo", "PutMedia.ErrorAckCount", "StreamName", var.secciones.kinesis_video.nombre_stream]
      ]
    }
  ] : []

  widgets_dashboard = concat(local.widgets_ecs, local.widgets_alb, local.widgets_aurora, local.widgets_kinesis)

  metricas_alarmas = merge(
    local.ecs_habilitado ? {
      ecs_cpu = {
        namespace   = "AWS/ECS"
        metrica     = "CPUUtilization"
        estadistica = "Average"
        dimensiones = { ClusterName = var.secciones.ecs.nombre_cluster, ServiceName = var.secciones.ecs.nombre_servicio }
      }
      ecs_memoria = {
        namespace   = "AWS/ECS"
        metrica     = "MemoryUtilization"
        estadistica = "Average"
        dimensiones = { ClusterName = var.secciones.ecs.nombre_cluster, ServiceName = var.secciones.ecs.nombre_servicio }
      }
    } : {},
    local.alb_habilitado ? {
      alb_5xx = {
        namespace   = "AWS/ApplicationELB"
        metrica     = "HTTPCode_ELB_5XX_Count"
        estadistica = "Sum"
        dimensiones = { LoadBalancer = var.secciones.alb.sufijo_load_balancer }
      }
      alb_tiempo_respuesta = {
        namespace   = "AWS/ApplicationELB"
        metrica     = "TargetResponseTime"
        estadistica = "Average"
        dimensiones = { LoadBalancer = var.secciones.alb.sufijo_load_balancer, TargetGroup = var.secciones.alb.sufijo_target_group }
      }
      alb_destinos_saludables = {
        namespace   = "AWS/ApplicationELB"
        metrica     = "HealthyHostCount"
        estadistica = "Minimum"
        dimensiones = { LoadBalancer = var.secciones.alb.sufijo_load_balancer, TargetGroup = var.secciones.alb.sufijo_target_group }
      }
    } : {},
    local.aurora_habilitada ? merge([
      for instancia in var.secciones.aurora.identificadores_instancias : {
        for clave, metrica in {
          aurora_cpu           = { nombre = "CPUUtilization", estadistica = "Average" }
          aurora_conexiones    = { nombre = "DatabaseConnections", estadistica = "Maximum" }
          aurora_memoria_libre = { nombre = "FreeableMemory", estadistica = "Minimum" }
          } : "${clave}-${instancia}" => {
          namespace    = "AWS/RDS"
          metrica      = metrica.nombre
          estadistica  = metrica.estadistica
          dimensiones  = { DBInstanceIdentifier = instancia }
          clave_alarma = clave
        }
      }
    ]...) : {}
  )

  alarmas_activas = {
    for clave, metrica in local.metricas_alarmas : clave => merge(metrica, {
      configuracion = var.alarmas[try(metrica.clave_alarma, clave)]
    })
    if try(var.alarmas[try(metrica.clave_alarma, clave)] != null, false)
  }
}

resource "aws_cloudwatch_log_group" "nuevo" {
  for_each = local.grupos_logs_nuevos

  name                        = each.value.nombre
  retention_in_days           = each.value.retencion_dias
  kms_key_id                  = each.value.arn_clave_kms
  deletion_protection_enabled = each.value.proteger_eliminacion

  tags = {
    Gestionado = "Terraform"
    Modulo     = "monitoreo"
  }
}

data "aws_cloudwatch_log_group" "existente" {
  for_each = local.grupos_logs_existentes
  name     = each.value.nombre
}

resource "aws_cloudwatch_dashboard" "this" {
  count = var.nombre_dashboard != null && length(local.widgets_dashboard) > 0 ? 1 : 0

  dashboard_name = var.nombre_dashboard
  dashboard_body = jsonencode({
    widgets = [
      for indice, widget in local.widgets_dashboard : {
        type   = "metric"
        x      = (indice % 2) * 12
        y      = floor(indice / 2) * 6
        width  = 12
        height = 6
        properties = {
          metrics = widget.metricas
          period  = var.periodo_dashboard_segundos
          stat    = widget.estadistica
          region  = var.aws_region
          title   = widget.titulo
          view    = "timeSeries"
        }
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = local.alarmas_activas

  alarm_name          = "${var.prefijo_nombre}-${each.key}"
  alarm_description   = "Alarma CloudWatch configurable para ${each.value.metrica}."
  namespace           = each.value.namespace
  metric_name         = each.value.metrica
  statistic           = each.value.estadistica
  dimensions          = each.value.dimensiones
  period              = each.value.configuracion.periodo_segundos
  evaluation_periods  = each.value.configuracion.evaluaciones
  threshold           = each.value.configuracion.umbral
  comparison_operator = each.value.configuracion.comparador
  datapoints_to_alarm = each.value.configuracion.puntos_alarma
  treat_missing_data  = each.value.configuracion.tratamiento_sin_datos
  alarm_actions       = var.arn_topic_sns == null ? [] : [var.arn_topic_sns]
  actions_enabled     = var.arn_topic_sns != null
}
