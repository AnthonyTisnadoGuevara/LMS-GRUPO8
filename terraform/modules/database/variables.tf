variable "nombre_proyecto" {
  description = "Nombre del proyecto usado en los identificadores y etiquetas."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenece el clúster de base de datos."
  type        = string
}

variable "ids_subredes_privadas_datos" {
  description = "Identificadores de las dos subredes privadas de datos en Availability Zones distintas."
  type        = list(string)

  validation {
    condition     = length(var.ids_subredes_privadas_datos) == 2 && length(distinct(var.ids_subredes_privadas_datos)) == 2
    error_message = "Aurora requiere dos subredes privadas de datos distintas."
  }
}

variable "zonas_disponibilidad" {
  description = "Dos Availability Zones distintas en el mismo orden que las subredes privadas de datos."
  type        = list(string)

  validation {
    condition     = length(var.zonas_disponibilidad) == 2 && length(distinct(var.zonas_disponibilidad)) == 2
    error_message = "Las instancias Aurora deben distribuirse en dos Availability Zones distintas."
  }
}

variable "id_grupo_seguridad_datos" {
  description = "Security Group privado que permite PostgreSQL únicamente desde el Security Group de la API."
  type        = string
}

variable "version_motor" {
  description = "Versión de Aurora PostgreSQL aprobada para el entorno."
  type        = string
}

variable "nombre_base_datos" {
  description = "Nombre aprobado para la base de datos inicial del clúster."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.nombre_base_datos))
    error_message = "El nombre de la base debe iniciar con una letra y contener solo letras, números o guion bajo."
  }
}

variable "usuario_administrador" {
  description = "Usuario maestro inicial de Aurora; RDS administra su contraseña mediante Secrets Manager."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.usuario_administrador))
    error_message = "El usuario maestro debe iniciar con una letra y contener solo letras, números o guion bajo."
  }
}

variable "puerto_postgresql" {
  description = "Puerto de escucha de Aurora PostgreSQL; 5432 es el puerto de referencia de PostgreSQL."
  type        = number
  default     = 5432

  validation {
    condition     = var.puerto_postgresql >= 1 && var.puerto_postgresql <= 65535 && floor(var.puerto_postgresql) == var.puerto_postgresql
    error_message = "El puerto PostgreSQL debe ser un entero entre 1 y 65535."
  }
}

variable "clase_instancia_writer" {
  description = "Clase aprobada para la instancia Writer de Aurora."
  type        = string
}

variable "clase_instancia_reader" {
  description = "Clase aprobada para la instancia Reader/Failover de Aurora."
  type        = string
}

variable "retencion_backups_dias" {
  description = "Retención aprobada para los backups automáticos de Aurora, entre 1 y 35 días."
  type        = number

  validation {
    condition     = var.retencion_backups_dias >= 1 && var.retencion_backups_dias <= 35 && floor(var.retencion_backups_dias) == var.retencion_backups_dias
    error_message = "La retención de backups de Aurora debe ser un entero entre 1 y 35 días."
  }
}

variable "ventana_backup" {
  description = "Ventana UTC aprobada para los backups automáticos de Aurora."
  type        = string
}

variable "ventana_mantenimiento" {
  description = "Ventana UTC aprobada para el mantenimiento de Aurora."
  type        = string
}

variable "exportaciones_logs" {
  description = "Tipos de logs de Aurora PostgreSQL que se exportarán a CloudWatch Logs."
  type        = list(string)
}

variable "aplicar_cambios_inmediatamente" {
  description = "Indica si los cambios de configuración se aplican inmediatamente en vez de esperar la ventana de mantenimiento."
  type        = bool
}

variable "permitir_actualizacion_mayor" {
  description = "Indica si se permite actualizar la versión mayor del motor en cambios del clúster."
  type        = bool
}

variable "actualizar_version_menor_automaticamente" {
  description = "Indica si RDS puede aplicar automáticamente actualizaciones menores del motor en las instancias."
  type        = bool
}

variable "prioridad_promocion_reader" {
  description = "Nivel de promoción de la réplica Reader para failover; el rango admitido por Aurora es de 0 a 15."
  type        = number

  validation {
    condition     = var.prioridad_promocion_reader >= 0 && var.prioridad_promocion_reader <= 15 && floor(var.prioridad_promocion_reader) == var.prioridad_promocion_reader
    error_message = "La prioridad de promoción debe ser un entero entre 0 y 15."
  }
}

variable "identificador_snapshot_final" {
  description = "Identificador aprobado para el snapshot final si el clúster se elimina tras desactivar la protección."
  type        = string
}
