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
      arn = "arn:aws:elasticloadbalancing:us-east-2:123456789012:loadbalancer/app/mock/1234567890123456"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-2:123456789012:targetgroup/mock/1234567890123456"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_rds_cluster" {
    defaults = {
      endpoint = "writer.cluster.example.amazonaws.com"
      port     = 5432
    }
  }

  mock_resource "aws_cognito_user_pool" {
    defaults = {
      id = "us-east-2_mock"
    }
  }

  mock_resource "aws_cognito_user_pool_client" {
    defaults = {
      id = "mock-client-id"
    }
  }
}

variables {
  cidr_entrada_https = ["198.51.100.0/24"]
  configuracion_api = {
    imagen_tag          = "imagen-prueba"
    certificado_tls_arn = "arn:aws:acm:us-east-2:000000000000:certificate/mock"
    origen_frontend     = "https://lms.example.invalid"
    cpu_tarea           = 1024
    memoria_tarea       = 2048
    cantidad_deseada    = 1
    retencion_logs_dias = 30
    database_provider   = "supabase"
    auth_provider       = "local"
    secretos_arn = {
      SUPABASE_DB_URL             = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-url"
      SUPABASE_DB_USERNAME        = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-username"
      SUPABASE_DB_PASSWORD        = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-password"
      SUPABASE_MIGRATION_USERNAME = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-migration-username"
      SUPABASE_MIGRATION_PASSWORD = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-migration-password"
      JWT_SECRET                  = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-jwt"
    }
  }
}

run "valida_integracion_ecs_backend" {
  command = apply

  assert {
    condition     = output.ruta_health_check_api == "/actuator/health"
    error_message = "El Target Group debe verificar el endpoint de salud público del backend."
  }

  assert {
    condition     = output.arn_rol_tarea_api == output.arn_rol_tarea_definicion_api
    error_message = "La Task Definition debe usar el rol IAM de runtime de la tarea."
  }

  assert {
    condition     = output.url_repositorio_ecr_api != null && output.dns_balanceador_api != null
    error_message = "La configuración integrada debe exponer ECR y el ALB."
  }
}

run "integra_salidas_de_aurora_y_cognito" {
  command = apply

  variables {
    cidr_entrada_https = ["198.51.100.0/24"]
    configuracion_api = {
      imagen_tag          = "imagen-prueba"
      certificado_tls_arn = "arn:aws:acm:us-east-2:000000000000:certificate/mock"
      origen_frontend     = "https://lms.example.invalid"
      cpu_tarea           = 1024
      memoria_tarea       = 2048
      cantidad_deseada    = 1
      retencion_logs_dias = 30
      database_provider   = "aurora"
      auth_provider       = "cognito"
      aurora_secret_arn   = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-application"
      secretos_arn = {
        JWT_SECRET = "arn:aws:secretsmanager:us-east-2:000000000000:secret:mock-jwt"
      }
    }
    configuracion_aurora = {
      version_motor                            = "16.4"
      nombre_base_datos                        = "lms_test"
      usuario_administrador                    = "usuario_test"
      puerto_postgresql                        = 5432
      clase_instancia_writer                   = "db.serverless"
      clase_instancia_reader                   = "db.serverless"
      retencion_backups_dias                   = 7
      ventana_backup                           = "03:00-04:00"
      ventana_mantenimiento                    = "sun:04:00-sun:05:00"
      exportaciones_logs                       = ["postgresql"]
      aplicar_cambios_inmediatamente           = false
      permitir_actualizacion_mayor             = false
      actualizar_version_menor_automaticamente = true
      prioridad_promocion_reader               = 1
      identificador_snapshot_final             = "snapshot-test"
    }
    configuracion_cognito = {
      nombre_user_pool       = "lms-test"
      nombre_cliente         = "lms-spa-test"
      atributos_usuario      = ["email"]
      atributos_verificados  = ["email"]
      configuracion_mfa      = "OFF"
      proteccion_eliminacion = "ACTIVE"
      politica_contrasenas = {
        longitud_minima        = 12
        requiere_minusculas    = true
        requiere_numeros       = true
        requiere_simbolos      = true
        requiere_mayusculas    = true
        vigencia_temporal_dias = 7
      }
      flujos_autenticacion        = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
      flujos_oauth                = []
      alcances_oauth              = []
      proveedores_identidad       = ["COGNITO"]
      urls_callback               = ["https://lms.example.invalid/callback"]
      urls_cierre_sesion          = ["https://lms.example.invalid/logout"]
      validez_token_acceso        = 15
      validez_token_id            = 15
      validez_token_actualizacion = 30
      unidad_token_acceso         = "minutes"
      unidad_token_id             = "minutes"
      unidad_token_actualizacion  = "days"
    }
  }

  assert {
    condition     = output.endpoint_aurora_writer != null && output.id_user_pool_cognito != null && output.id_cliente_cognito != null
    error_message = "El backend debe recibir outputs del módulo Aurora y del cliente Cognito configurado."
  }

  assert {
    condition     = output.arn_rol_tarea_api == output.arn_rol_tarea_definicion_api
    error_message = "La Task Definition debe usar el rol de runtime incluso con Aurora habilitado."
  }
}
