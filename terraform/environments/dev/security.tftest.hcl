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
}

mock_provider "aws" {
  alias = "virginia"
}

# Valores simulados de Aurora para validar módulos sin crear recursos reales.
variables {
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
}

run "acepta_cidr_institucional_valido" {
  command = plan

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
  }
}

run "rechaza_rango_ipv4_universal" {
  command = plan

  variables {
    cidr_entrada_https               = ["0.0.0.0/0"]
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
  }

  expect_failures = [var.cidr_entrada_https]
}

run "rechaza_cidr_ipv4_malformado" {
  command = plan

  variables {
    cidr_entrada_https               = ["no-es-un-cidr"]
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
  }

  expect_failures = [var.cidr_entrada_https]
}

run "rechaza_lista_de_cidr_vacia" {
  command = plan

  variables {
    cidr_entrada_https               = []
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
  }

  expect_failures = [var.cidr_entrada_https]
}
