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

  mock_resource "aws_s3_bucket" {
    defaults = {
      id                          = "bucket-frontend-simulado"
      arn                         = "arn:aws:s3:::bucket-frontend-simulado"
      bucket_regional_domain_name = "bucket-frontend-simulado.s3.example.invalid"
    }
  }

  mock_resource "aws_cloudfront_distribution" {
    defaults = {
      id             = "E123456789MOCK"
      arn            = "arn:aws:cloudfront::123456789012:distribution/E123456789MOCK"
      domain_name    = "d123456789mock.cloudfront.net"
      hosted_zone_id = "Z2FDTNDATAQYW2"
    }
  }

  mock_resource "aws_wafv2_web_acl" {
    defaults = {
      id  = "web-acl-mock"
      arn = "arn:aws:wafv2:us-east-1:123456789012:global/webacl/frontend/mock"
    }
  }
}

mock_provider "aws" {
  alias = "virginia"
}

run "integra_s3_waf_cloudfront_y_route53" {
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

    configuracion_frontend = {
      nombre_bucket                = "bucket-frontend-simulado"
      dominios                     = ["lms.example.invalid"]
      nombres_registro             = ["lms.example.invalid"]
      tipos_registro               = ["A", "AAAA"]
      id_zona_hospedada            = "Z123EXAMPLE"
      arn_certificado_acm          = "arn:aws:acm:us-east-1:123456789012:certificate/prueba"
      clase_precio                 = "PriceClass_100"
      ttl_minimo                   = 0
      ttl_predeterminado           = 300
      ttl_maximo                   = 3600
      solicitudes_maximas_por_ip   = 1000
      prioridad_limite_solicitudes = 100
      grupos_reglas_administradas = [{
        nombre       = "reglas-comunes-prueba"
        nombre_grupo = "AWSManagedRulesCommonRuleSet"
        proveedor    = "AWS"
        prioridad    = 10
        solo_contar  = true
      }]
    }
  }

  assert {
    condition     = output.id_bucket_frontend == "bucket-frontend-simulado"
    error_message = "El entorno debe crear el bucket S3 configurado para el frontend."
  }

  assert {
    condition = (
      output.id_distribucion_cloudfront_frontend == "E123456789MOCK" &&
      output.dominio_cloudfront_frontend == "d123456789mock.cloudfront.net" &&
      length(output.fqdn_frontend) == 2
    )
    error_message = "CloudFront y Route 53 deben exponer la distribución y sus registros alias."
  }

  assert {
    condition = (
      alltrue(values(output.seguridad_bucket_frontend.bloqueo_publico)) &&
      output.seguridad_bucket_frontend.algoritmo_cifrado == "AES256" &&
      output.seguridad_bucket_frontend.versionado == "Enabled"
    )
    error_message = "El bucket debe permanecer privado, cifrado y versionado."
  }
}
