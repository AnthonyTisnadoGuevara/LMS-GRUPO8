mock_provider "aws" {
  mock_data "aws_cloudwatch_log_group" {
    defaults = {
      name = "/ecs/proyecto/dev/api"
      arn  = "arn:aws:logs:us-east-1:123456789012:log-group:/ecs/proyecto/dev/api"
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      name = "/aplicacion/nueva"
      arn  = "arn:aws:logs:us-east-1:123456789012:log-group:/aplicacion/nueva"
    }
  }

  mock_resource "aws_cloudwatch_dashboard" {
    defaults = {
      dashboard_name = "dashboard-simulado"
    }
  }

  mock_resource "aws_cloudwatch_metric_alarm" {
    defaults = {
      alarm_name = "alarma-simulada"
    }
  }
}

run "deshabilita_componentes_opcionales_sin_referencias" {
  command = apply

  variables {
    aws_region     = "us-east-1"
    prefijo_nombre = "monitor-prueba"
  }

  assert {
    condition = (
      output.nombre_dashboard == null &&
      length(output.nombres_alarmas) == 0 &&
      length(output.nombres_grupos_logs) == 0 &&
      length(output.arns_grupos_logs) == 0 &&
      !output.acciones_alarmas_habilitadas
    )
    error_message = "Sin identificadores opcionales, outputs deben ser vacíos/null y no crear alarmas ni dashboard."
  }
}

run "crea_dashboard_alarmas_y_grupo_sin_duplicar_ecs" {
  command = apply

  variables {
    aws_region     = "us-east-1"
    prefijo_nombre = "monitor-prueba"

    grupos_logs = {
      aplicacion = {
        nombre         = "/aplicacion/nueva"
        crear          = true
        retencion_dias = 14
      }
      ecs_api = {
        nombre = "/ecs/proyecto/dev/api"
        crear  = false
      }
    }

    secciones = {
      ecs = {
        nombre_cluster  = "cluster-prueba"
        nombre_servicio = "servicio-prueba"
      }
      alb = {
        sufijo_load_balancer = "app/alb-prueba/0123456789abcdef"
        sufijo_target_group  = "targetgroup/api-prueba/0123456789abcdef"
      }
      aurora = {
        identificadores_instancias = ["aurora-writer-prueba", "aurora-reader-prueba"]
      }
      kinesis_video = {
        nombre_stream = "stream-prueba"
      }
    }

    nombre_dashboard           = "dashboard-simulado"
    periodo_dashboard_segundos = 60
    arn_topic_sns              = "arn:aws:sns:us-east-1:123456789012:topic-existente"

    alarmas = {
      ecs_cpu = {
        umbral           = 80
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      ecs_memoria = {
        umbral           = 80
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      alb_5xx = {
        umbral           = 5
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      alb_tiempo_respuesta = {
        umbral           = 1
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      alb_destinos_saludables = {
        umbral           = 1
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "LessThanThreshold"
      }
      aurora_cpu = {
        umbral           = 80
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      aurora_conexiones = {
        umbral           = 100
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "GreaterThanOrEqualToThreshold"
      }
      aurora_memoria_libre = {
        umbral           = 100000000
        periodo_segundos = 60
        evaluaciones     = 2
        comparador       = "LessThanThreshold"
      }
    }
  }

  assert {
    condition = (
      output.nombre_dashboard == "dashboard-simulado" &&
      output.acciones_alarmas_habilitadas &&
      output.nombres_grupos_logs["aplicacion"] == "/aplicacion/nueva" &&
      output.nombres_grupos_logs["ecs_api"] == "/ecs/proyecto/dev/api" &&
      length(output.nombres_alarmas) == 11
    )
    error_message = "Debe integrar dashboard, alarmas y grupos nuevos/existentes en las secciones configuradas."
  }

  assert {
    condition     = length(jsondecode(output.contenido_dashboard).widgets) == 13
    error_message = "El dashboard debe construir los widgets de ECS, ALB, instancias Aurora y Kinesis habilitados."
  }

  assert {
    condition = contains([
      for widget in jsondecode(output.contenido_dashboard).widgets :
      jsonencode(widget.properties.metrics)
    ], jsonencode([["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "aurora-writer-prueba"]]))
    error_message = "Las métricas Aurora deben usar la dimensión DBInstanceIdentifier."
  }
}
