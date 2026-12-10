output "identificador_cluster" {
  description = "Identificador del clúster Aurora PostgreSQL."
  value       = aws_rds_cluster.aurora.id
}

output "arn_cluster" {
  description = "ARN del clúster Aurora para integrarlo con servicios de respaldo y monitoreo."
  value       = aws_rds_cluster.aurora.arn
}

output "endpoint_writer" {
  description = "Endpoint de clúster para conexiones de lectura y escritura y recuperación de failover."
  value       = aws_rds_cluster.aurora.endpoint
}

output "endpoint_reader" {
  description = "Endpoint Reader para conexiones de solo lectura; no se enruta al backend en esta etapa."
  value       = aws_rds_cluster.aurora.reader_endpoint
}

output "puerto" {
  description = "Puerto PostgreSQL configurado en Aurora."
  value       = aws_rds_cluster.aurora.port
}

output "arn_secreto_administrador" {
  description = "ARN del secreto maestro generado y administrado por RDS; no expone su valor."
  value       = try(aws_rds_cluster.aurora.master_user_secret[0].secret_arn, null)
  sensitive   = true
}

output "nombre_grupo_subredes" {
  description = "Nombre del DB Subnet Group privado utilizado por Aurora."
  value       = aws_db_subnet_group.aurora.name
}

output "ids_subredes_grupo" {
  description = "Identificadores de las subredes privadas asociadas al DB Subnet Group."
  value       = aws_db_subnet_group.aurora.subnet_ids
}

output "ids_grupos_seguridad" {
  description = "Security Groups asociados al clúster Aurora."
  value       = aws_rds_cluster.aurora.vpc_security_group_ids
}

output "zonas_instancias" {
  description = "Availability Zone de las instancias Writer y Reader."
  value = {
    writer = aws_rds_cluster_instance.writer.availability_zone
    reader = aws_rds_cluster_instance.reader.availability_zone
  }
}

output "instancias_publicas" {
  description = "Indicador de exposición pública de las instancias Aurora."
  value = {
    writer = aws_rds_cluster_instance.writer.publicly_accessible
    reader = aws_rds_cluster_instance.reader.publicly_accessible
  }
}

output "cifrado_habilitado" {
  description = "Indica si el almacenamiento del clúster está cifrado."
  value       = aws_rds_cluster.aurora.storage_encrypted
}

output "proteccion_eliminacion_habilitada" {
  description = "Indica si el clúster tiene protección contra eliminación."
  value       = aws_rds_cluster.aurora.deletion_protection
}

output "secreto_maestro_administrado_por_rds" {
  description = "Indica si RDS administra el secreto del usuario maestro."
  value       = aws_rds_cluster.aurora.manage_master_user_password
}
