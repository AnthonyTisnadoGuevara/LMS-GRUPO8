resource "aws_db_subnet_group" "aurora" {
  name       = "${var.nombre_proyecto}-${var.entorno}-datos"
  subnet_ids = var.ids_subredes_privadas_datos

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-datos"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_rds_cluster" "aurora" {
  cluster_identifier              = "${var.nombre_proyecto}-${var.entorno}-aurora"
  engine                          = "aurora-postgresql"
  engine_version                  = var.version_motor
  database_name                   = var.nombre_base_datos
  master_username                 = var.usuario_administrador
  manage_master_user_password     = true
  port                            = var.puerto_postgresql
  db_subnet_group_name            = aws_db_subnet_group.aurora.name
  vpc_security_group_ids          = [var.id_grupo_seguridad_datos]
  availability_zones              = var.zonas_disponibilidad
  storage_encrypted               = true
  backup_retention_period         = var.retencion_backups_dias
  preferred_backup_window         = var.ventana_backup
  preferred_maintenance_window    = var.ventana_mantenimiento
  enabled_cloudwatch_logs_exports = var.exportaciones_logs
  apply_immediately               = var.aplicar_cambios_inmediatamente
  allow_major_version_upgrade     = var.permitir_actualizacion_mayor
  deletion_protection             = true
  copy_tags_to_snapshot           = true
  skip_final_snapshot             = false
  final_snapshot_identifier       = var.identificador_snapshot_final

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-aurora"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_rds_cluster_instance" "writer" {
  identifier                 = "${var.nombre_proyecto}-${var.entorno}-aurora-writer"
  cluster_identifier         = aws_rds_cluster.aurora.id
  engine                     = aws_rds_cluster.aurora.engine
  engine_version             = aws_rds_cluster.aurora.engine_version
  instance_class             = var.clase_instancia_writer
  availability_zone          = var.zonas_disponibilidad[0]
  promotion_tier             = 0
  auto_minor_version_upgrade = var.actualizar_version_menor_automaticamente
  publicly_accessible        = false

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-aurora-writer"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Rol      = "writer"
  }
}

resource "aws_rds_cluster_instance" "reader" {
  identifier                 = "${var.nombre_proyecto}-${var.entorno}-aurora-reader"
  cluster_identifier         = aws_rds_cluster.aurora.id
  engine                     = aws_rds_cluster.aurora.engine
  engine_version             = aws_rds_cluster.aurora.engine_version
  instance_class             = var.clase_instancia_reader
  availability_zone          = var.zonas_disponibilidad[1]
  promotion_tier             = var.prioridad_promocion_reader
  auto_minor_version_upgrade = var.actualizar_version_menor_automaticamente
  publicly_accessible        = false

  # La primera instancia creada establece el Writer inicial del clúster.
  depends_on = [aws_rds_cluster_instance.writer]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-aurora-reader"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Rol      = "reader-failover"
  }
}
