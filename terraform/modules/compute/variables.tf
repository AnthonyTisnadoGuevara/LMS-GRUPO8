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
    SUPABASE_DB_URL       = string
    SUPABASE_DB_USERNAME  = string
    SUPABASE_DB_PASSWORD  = string
    DB_MIGRATION_USERNAME = string
    DB_MIGRATION_PASSWORD = string
    JWT_SECRET            = string
  })
}
