variable "nombre_proyecto" {
  description = "Nombre del proyecto usado para identificar los recursos de cómputo."
  type        = string
}

variable "entorno" {
  description = "Entorno al que pertenecen los recursos de cómputo."
  type        = string
}

variable "aws_region" {
  description = "Región de AWS donde se ejecutará el servicio."
  type        = string
}

variable "id_vpc" {
  description = "Identificador de la VPC que contiene las subredes y grupos de seguridad."
  type        = string
}

variable "ids_subredes_publicas" {
  description = "Identificadores de las subredes públicas que alojarán el balanceador."
  type        = list(string)

  validation {
    condition     = length(var.ids_subredes_publicas) == 2
    error_message = "El balanceador requiere las dos subredes públicas de la arquitectura."
  }
}

variable "ids_subredes_privadas_aplicaciones" {
  description = "Identificadores de las subredes privadas donde se ejecutarán las tareas."
  type        = list(string)

  validation {
    condition     = length(var.ids_subredes_privadas_aplicaciones) == 2
    error_message = "El servicio requiere las dos subredes privadas de aplicaciones."
  }
}

variable "ids_tablas_rutas_privadas_aplicaciones" {
  description = "Identificadores de las tablas de rutas privadas asociadas a las subredes de aplicaciones."
  type        = list(string)

  validation {
    condition     = length(var.ids_tablas_rutas_privadas_aplicaciones) == 2
    error_message = "El endpoint Gateway de S3 requiere las dos tablas de rutas privadas de aplicaciones."
  }
}

variable "id_grupo_balanceador" {
  description = "Identificador del Security Group HTTPS del balanceador."
  type        = string
}

variable "id_grupo_aplicacion" {
  description = "Identificador del Security Group de la API, limitado al balanceador y PostgreSQL."
  type        = string
}

variable "imagen_tag" {
  description = "Etiqueta de la imagen del backend almacenada en el repositorio ECR del módulo."
  type        = string
}

variable "certificado_tls_arn" {
  description = "ARN del certificado ACM regional asociado al listener HTTPS."
  type        = string
}

variable "origen_frontend" {
  description = "Origen HTTPS autorizado por la configuración CORS del backend."
  type        = string
}

variable "database_provider" {
  description = "Proveedor de base de datos seleccionado por la configuración del backend."
  type        = string
  default     = "supabase"

  validation {
    condition     = contains(["supabase", "aurora"], var.database_provider)
    error_message = "El proveedor debe ser supabase o aurora."
  }
}

variable "aurora_secret_arn" {
  description = "ARN del secreto de aplicación Aurora con host, puerto, dbname, username, password, migration_username y migration_password."
  type        = string
  default     = ""

  validation {
    condition     = var.database_provider != "aurora" || (length(trimspace(var.aurora_secret_arn)) > 0 && length(trimspace(var.aurora_ssl_root_cert)) > 0 && length(trimspace(var.aurora_db_host)) > 0 && length(trimspace(var.aurora_db_port)) > 0 && length(trimspace(var.aurora_db_name)) > 0)
    error_message = "Aurora requiere endpoint, puerto, base, ARN del secreto de aplicación y certificado CA."
  }
}

variable "aurora_ssl_root_cert" {
  description = "Ruta absoluta al bundle CA de RDS disponible dentro de la imagen del backend."
  type        = string
  default     = "/app/certs/rds-global-bundle.pem"
}

variable "aurora_db_host" {
  description = "Endpoint Writer obtenido de la salida del módulo Aurora."
  type        = string
  default     = ""
}

variable "aurora_db_port" {
  description = "Puerto PostgreSQL obtenido de la salida del módulo Aurora."
  type        = string
  default     = ""
}

variable "aurora_db_name" {
  description = "Nombre de base configurado para el módulo Aurora."
  type        = string
  default     = ""
}

variable "auth_provider" {
  description = "Proveedor de autenticación que utilizará el backend."
  type        = string
  default     = "local"

  validation {
    condition     = contains(["local", "cognito"], var.auth_provider)
    error_message = "El proveedor de autenticación debe ser local o cognito."
  }
}

variable "cognito_region" {
  description = "Región del User Pool de Cognito."
  type        = string
  default     = ""
}

variable "cognito_user_pool_id" {
  description = "Identificador del User Pool de Cognito."
  type        = string
  default     = ""
}

variable "cognito_app_client_id" {
  description = "Identificador del cliente público de Cognito."
  type        = string
  default     = ""
}

variable "cpu_tarea" {
  description = "Unidades de CPU Fargate asignadas a la tarea."
  type        = number
}

variable "memoria_tarea" {
  description = "Memoria en MiB asignada a la tarea Fargate."
  type        = number
}

variable "cantidad_deseada" {
  description = "Cantidad de tareas que ECS mantiene en ejecución."
  type        = number
}

variable "retencion_logs_dias" {
  description = "Retención de los registros de la tarea en CloudWatch Logs."
  type        = number
}

variable "secretos_arn" {
  description = "ARN individuales de Secrets Manager referenciados por la configuración del backend."
  type = object({
    SUPABASE_DB_URL             = optional(string)
    SUPABASE_DB_USERNAME        = optional(string)
    SUPABASE_DB_PASSWORD        = optional(string)
    SUPABASE_MIGRATION_USERNAME = optional(string)
    SUPABASE_MIGRATION_PASSWORD = optional(string)
    JWT_SECRET                  = string
  })

  validation {
    condition = var.database_provider != "supabase" || alltrue([
      for arn in [
        var.secretos_arn.SUPABASE_DB_URL,
        var.secretos_arn.SUPABASE_DB_USERNAME,
        var.secretos_arn.SUPABASE_DB_PASSWORD,
        var.secretos_arn.SUPABASE_MIGRATION_USERNAME,
        var.secretos_arn.SUPABASE_MIGRATION_PASSWORD,
        var.secretos_arn.JWT_SECRET
      ] : arn != null && length(trimspace(arn)) > 0
    ])
    error_message = "Supabase requiere los ARN configurados para conexión, migraciones y firma JWT."
  }

}
