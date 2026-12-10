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

  mock_resource "aws_db_subnet_group" {
    defaults = {
      id = "lmsiac-dev-datos"
    }
  }

  mock_resource "aws_rds_cluster" {
    defaults = {
      id                 = "lmsiac-dev-aurora"
      endpoint           = "writer.example.invalid"
      reader_endpoint    = "reader.example.invalid"
      master_user_secret = [{ secret_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:mock" }]
    }
  }

  mock_resource "aws_rds_cluster_instance" {
    defaults = {
      id = "aurora-instance-mock"
    }
  }
}

mock_provider "aws" {
  alias = "virginia"
}

run "crea_cluster_privado_writer_reader_y_outputs" {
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

    version_motor_aurora                            = "15.0"
    nombre_base_datos_aurora                        = "lms_test"
    usuario_administrador_aurora                    = "lmsadmin"
    clase_instancia_writer_aurora                   = "db.example.writer"
    clase_instancia_reader_aurora                   = "db.example.reader"
    retencion_backups_aurora_dias                   = 7
    ventana_backup_aurora                           = "03:00-04:00"
    ventana_mantenimiento_aurora                    = "sun:04:00-sun:05:00"
    exportaciones_logs_aurora                       = ["postgresql"]
    aplicar_cambios_aurora_inmediatamente           = false
    permitir_actualizacion_mayor_aurora             = false
    actualizar_version_menor_aurora_automaticamente = true
    prioridad_promocion_reader_aurora               = 1
    identificador_snapshot_final_aurora             = "lmsiac-dev-aurora-snapshot-test"
  }

  assert {
    condition     = length(module.database.ids_subredes_grupo) == 2
    error_message = "El DB Subnet Group debe incluir las dos subredes privadas de datos."
  }

  assert {
    condition = (
      module.database.cifrado_habilitado &&
      module.database.proteccion_eliminacion_habilitada &&
      module.database.secreto_maestro_administrado_por_rds
    )
    error_message = "El clúster debe cifrar almacenamiento, protegerse contra eliminación y administrar el secreto maestro con RDS."
  }

  assert {
    condition = (
      toset(module.database.ids_grupos_seguridad) == toset([module.security.id_grupo_datos]) &&
      module.database.instancias_publicas.writer == false &&
      module.database.instancias_publicas.reader == false
    )
    error_message = "Aurora debe usar el Security Group privado de datos y no ser públicamente accesible."
  }

  assert {
    condition = (
      module.database.zonas_instancias.writer != module.database.zonas_instancias.reader &&
      output.endpoint_writer_aurora == "writer.example.invalid" &&
      output.endpoint_reader_aurora == "reader.example.invalid"
    )
    error_message = "Writer y Reader deben distribuirse en dos zonas y exponerse mediante sus endpoints correspondientes."
  }
}
