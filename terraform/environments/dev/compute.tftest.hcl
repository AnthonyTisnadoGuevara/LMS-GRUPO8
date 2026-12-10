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

run "crea_componentes_compute_con_proveedor_simulado" {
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
  }

  assert {
    condition     = output.nombre_servicio_ecs_api == "lmsiac-dev-api"
    error_message = "El entorno debe exponer el servicio ECS del backend con el nombre derivado del proyecto y entorno."
  }

  assert {
    condition     = length(output.url_repositorio_ecr_api) > 0 && length(output.dns_balanceador_api) > 0
    error_message = "El módulo debe exponer las direcciones del repositorio ECR y del balanceador."
  }
}
