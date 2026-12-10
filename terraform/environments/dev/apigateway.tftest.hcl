mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_prefix_list" {
    defaults = {
      id = "pl-12345678"
    }
  }

  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:loadbalancer/app/prueba/1234567890123456"
    }
  }

  mock_resource "aws_lb_listener" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/prueba/1234567890123456/1234567890123456"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/prueba/1234567890123456"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/prueba"
    }
  }

  mock_resource "aws_cognito_user_pool" {
    defaults = {
      id  = "us-east-1_poolmock"
      arn = "arn:aws:cognito-idp:us-east-1:123456789012:userpool/us-east-1_poolmock"
    }
  }

  mock_resource "aws_cognito_user_pool_client" {
    defaults = {
      id = "clientmock123"
    }
  }

  mock_resource "aws_apigatewayv2_api" {
    defaults = {
      id           = "api-mock"
      api_endpoint = "https://api.example.invalid"
    }
  }

  mock_resource "aws_apigatewayv2_vpc_link" {
    defaults = {
      id = "vpclink-mock"
    }
  }

  mock_resource "aws_cloudwatch_event_bus" {}
  mock_resource "aws_cloudwatch_event_rule" {}
  mock_resource "aws_cloudwatch_event_target" {}
  mock_resource "aws_lambda_function" {}
  mock_resource "aws_lambda_permission" {}
  mock_resource "aws_sns_topic" {}
  mock_resource "aws_sns_topic_subscription" {}
  mock_resource "aws_kinesis_video_stream" {}
  mock_resource "aws_backup_vault" {}
  mock_resource "aws_backup_plan" {}
  mock_resource "aws_backup_selection" {}
}

mock_provider "aws" {
  alias = "virginia"
}

run "integra_cognito_http_api_vpc_link_y_alb" {
  command = apply

  variables {
    cidr_entrada_https               = ["198.51.100.0/24"]
    imagen_api_tag                   = "imagen-prueba"
    certificado_tls_arn              = "arn:aws:acm:us-east-1:123456789012:certificate/prueba"
    origen_frontend                  = "https://lms.example.invalid"
    cpu_tarea_api                    = 1024
    memoria_tarea_api                = 2048
    cantidad_deseada_api             = 1
    retencion_logs_dias              = 30
    secreto_db_url_arn               = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-url"
    secreto_db_usuario_arn           = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-usuario"
    secreto_db_contrasena_arn        = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-contrasena"
    secreto_migracion_usuario_arn    = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-migracion-usuario"
    secreto_migracion_contrasena_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-migracion-contrasena"
    secreto_jwt_arn                  = "arn:aws:secretsmanager:us-east-1:123456789012:secret:prueba-jwt"

    version_motor_aurora                            = "version-simulada"
    nombre_base_datos_aurora                        = "lms_test"
    usuario_administrador_aurora                    = "usuario_test"
    clase_instancia_writer_aurora                   = "clase-writer-simulada"
    clase_instancia_reader_aurora                   = "clase-reader-simulada"
    retencion_backups_aurora_dias                   = 7
    ventana_backup_aurora                           = "03:00-04:00"
    ventana_mantenimiento_aurora                    = "sun:04:00-sun:05:00"
    exportaciones_logs_aurora                       = ["postgresql"]
    aplicar_cambios_aurora_inmediatamente           = false
    permitir_actualizacion_mayor_aurora             = false
    actualizar_version_menor_aurora_automaticamente = true
    prioridad_promocion_reader_aurora               = 1
    identificador_snapshot_final_aurora             = "snapshot-simulado"

    configuracion_cognito = {
      nombre_user_pool       = "pool-simulado"
      nombre_cliente         = "spa-simulado"
      atributos_usuario      = ["email"]
      atributos_verificados  = ["email"]
      configuracion_mfa      = "OPTIONAL"
      proteccion_eliminacion = "ACTIVE"
      politica_contrasenas = {
        longitud_minima        = 12
        requiere_minusculas    = true
        requiere_numeros       = true
        requiere_simbolos      = true
        requiere_mayusculas    = true
        vigencia_temporal_dias = 7
      }
      flujos_autenticacion        = ["ALLOW_USER_SRP_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
      flujos_oauth                = ["code"]
      alcances_oauth              = ["openid", "email"]
      proveedores_identidad       = ["COGNITO"]
      urls_callback               = ["https://lms.example.invalid/callback"]
      urls_cierre_sesion          = ["https://lms.example.invalid/logout"]
      validez_token_acceso        = 1
      validez_token_id            = 1
      validez_token_actualizacion = 30
      unidad_token_acceso         = "hours"
      unidad_token_id             = "hours"
      unidad_token_actualizacion  = "days"
    }

    configuracion_api_gateway = {
      nombre_servidor_tls_alb = "lms-api.example.invalid"
      clave_ruta              = "ANY /{proxy+}"
      nombre_etapa            = "dev"
    }

    configuracion_eventbridge = {
      nombre_bus = "bus-simulado"
      reglas = {
        auditoria = {
          descripcion   = "Regla simulada"
          patron_evento = jsonencode({ source = ["test"] })
          habilitada    = true
        }
      }
      destinos = {}
    }
    configuracion_lambda = {
      funciones = {
        auditoria = {
          arn_rol_ejecucion = "arn:aws:iam::123456789012:role/rol-simulado"
          bucket_paquete    = "paquetes-simulados"
          clave_paquete     = "auditoria.zip"
          runtime           = "java21"
          handler           = "ejemplo.Handler::handleRequest"
          timeout           = 30
          memoria           = 512
          publicar          = false
          arquitecturas     = ["arm64"]
          variables_entorno = {}
        }
      }
      permisos_eventbridge = {}
    }
    configuracion_sns = {
      nombre        = "topico-simulado"
      suscripciones = {}
    }
    configuracion_kinesis_video = {
      flujos = {
        video = {
          retencion_horas = 0
        }
      }
    }
    configuracion_backup = {
      nombre_vault               = "vault-simulado"
      nombre_plan                = "plan-simulado"
      nombre_regla               = "regla-simulada"
      nombre_seleccion           = "seleccion-simulada"
      arn_rol_backup             = "arn:aws:iam::123456789012:role/backup-simulado"
      arns_recursos              = ["arn:aws:rds:us-east-1:123456789012:cluster:simulado", "arn:aws:s3:::bucket-simulado"]
      programacion               = "cron(0 5 * * ? *)"
      ventana_inicio_minutos     = 60
      ventana_completado_minutos = 180
      backup_continuo            = false
      retencion_dias             = 7
    }
  }

  assert {
    condition     = output.id_user_pool_cognito == "us-east-1_poolmock"
    error_message = "Cognito debe crear el User Pool necesario para la validación JWT."
  }

  assert {
    condition = (
      output.id_vpc_link_api_gateway == "vpclink-mock" &&
      output.url_api_gateway == "https://api.example.invalid/dev"
    )
    error_message = "La HTTP API debe exponer su URL y usar el VPC Link hacia el ALB."
  }

  assert {
    condition = (
      output.arns_funciones_lambda != null &&
      output.arn_topico_sns != null &&
      output.arns_flujos_kinesis_video != null &&
      output.id_plan_backup != null &&
      output.arns_reglas_eventbridge != null
    )
    error_message = "Los módulos opcionales de eventos, Lambda, SNS, Kinesis Video y Backup deben integrarse en el entorno dev."
  }
}
