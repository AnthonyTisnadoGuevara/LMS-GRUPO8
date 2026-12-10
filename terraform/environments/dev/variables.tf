variable "nombre_proyecto" {
  description = "Nombre corto del proyecto usado para identificar la infraestructura."
  type        = string
  default     = "lmsiac"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$", var.nombre_proyecto))
    error_message = "El nombre del proyecto debe tener entre 3 y 40 caracteres, comenzar y terminar con letra o número, y contener solo minúsculas, números o guiones."
  }
}

variable "entorno" {
  description = "Nombre del entorno al que pertenece la infraestructura."
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*$", var.entorno))
    error_message = "El entorno debe contener solo minúsculas, números y guiones, y comenzar con letra o número."
  }
}

variable "aws_region" {
  description = "Región de AWS en la que se crean los recursos del entorno."
  type        = string
  default     = "us-east-2"

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.aws_region))
    error_message = "Indique una región de AWS con un identificador válido."
  }
}

variable "cidr_vpc" {
  description = "Bloque CIDR IPv4 de la VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.cidr_vpc)) && try(cidrhost(var.cidr_vpc, 0) == split("/", var.cidr_vpc)[0], false)
    error_message = "El CIDR de la VPC debe ser un bloque IPv4 válido escrito desde su dirección de red."
  }
}

variable "zonas_disponibilidad" {
  description = "Dos zonas de disponibilidad de la región, una para cada subred de cada nivel."
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]

  validation {
    condition     = length(var.zonas_disponibilidad) == 2 && length(distinct(var.zonas_disponibilidad)) == 2 && alltrue([for zona in var.zonas_disponibilidad : startswith(zona, var.aws_region) && length(zona) > length(var.aws_region)])
    error_message = "Se deben indicar exactamente dos zonas de disponibilidad distintas que pertenezcan a la región configurada."
  }
}

variable "cidr_subredes_publicas" {
  description = "CIDR IPv4 de las dos subredes públicas, en el mismo orden que las zonas."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]

  validation {
    condition     = length(var.cidr_subredes_publicas) == 2 && alltrue([for cidr in var.cidr_subredes_publicas : can(cidrnetmask(cidr)) && try(cidrhost(cidr, 0) == split("/", cidr)[0], false)])
    error_message = "Se requieren dos bloques CIDR IPv4 válidos y alineados para las subredes públicas."
  }
}

variable "cidr_subredes_privadas_aplicaciones" {
  description = "CIDR IPv4 de las dos subredes privadas para aplicaciones, en el mismo orden que las zonas."
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]

  validation {
    condition     = length(var.cidr_subredes_privadas_aplicaciones) == 2 && alltrue([for cidr in var.cidr_subredes_privadas_aplicaciones : can(cidrnetmask(cidr)) && try(cidrhost(cidr, 0) == split("/", cidr)[0], false)])
    error_message = "Se requieren dos bloques CIDR IPv4 válidos y alineados para las subredes privadas de aplicaciones."
  }
}

variable "cidr_subredes_privadas_datos" {
  description = "CIDR IPv4 de las dos subredes privadas para datos, en el mismo orden que las zonas."
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24"]

  validation {
    condition = length(var.cidr_subredes_privadas_datos) == 2 && alltrue([
      for cidr in var.cidr_subredes_privadas_datos : can(cidrnetmask(cidr)) && try(cidrhost(cidr, 0) == split("/", cidr)[0], false)
    ])
    error_message = "Se requieren dos bloques CIDR IPv4 válidos y alineados para las subredes privadas de datos."
  }

  validation {
    condition = length(var.cidr_subredes_privadas_datos) == 2 && can(cidrnetmask(var.cidr_vpc)) && alltrue([
      for cidr in concat(var.cidr_subredes_publicas, var.cidr_subredes_privadas_aplicaciones, var.cidr_subredes_privadas_datos) :
      try(
        sum([for indice, octeto in split(".", cidrhost(cidr, 0)) : tonumber(octeto) * pow(256, 3 - indice)]) >=
        sum([for indice, octeto in split(".", cidrhost(var.cidr_vpc, 0)) : tonumber(octeto) * pow(256, 3 - indice)]) &&
        sum([for indice, octeto in split(".", cidrhost(cidr, -1)) : tonumber(octeto) * pow(256, 3 - indice)]) <=
        sum([for indice, octeto in split(".", cidrhost(var.cidr_vpc, -1)) : tonumber(octeto) * pow(256, 3 - indice)]),
        false
      )
    ])
    error_message = "Cada subred debe quedar completamente contenida dentro del bloque CIDR de la VPC."
  }

  validation {
    condition = length(var.cidr_subredes_privadas_datos) == 2 && alltrue(flatten([
      for indice_a, cidr_a in concat(var.cidr_subredes_publicas, var.cidr_subredes_privadas_aplicaciones, var.cidr_subredes_privadas_datos) : [
        for indice_b, cidr_b in concat(var.cidr_subredes_publicas, var.cidr_subredes_privadas_aplicaciones, var.cidr_subredes_privadas_datos) :
        try(
          sum([for indice, octeto in split(".", cidrhost(cidr_a, -1)) : tonumber(octeto) * pow(256, 3 - indice)]) <
          sum([for indice, octeto in split(".", cidrhost(cidr_b, 0)) : tonumber(octeto) * pow(256, 3 - indice)]) ||
          sum([for indice, octeto in split(".", cidrhost(cidr_b, -1)) : tonumber(octeto) * pow(256, 3 - indice)]) <
          sum([for indice, octeto in split(".", cidrhost(cidr_a, 0)) : tonumber(octeto) * pow(256, 3 - indice)]),
          false
        )
        if indice_b > indice_a
      ]
    ]))
    error_message = "Los CIDR de las seis subredes no deben solaparse entre sí."
  }
}


variable "cidr_entrada_https" {
  description = "Lista obligatoria de bloques IPv4 institucionales o del laboratorio autorizados para acceder al balanceador mediante HTTPS."
  type        = list(string)

  validation {
    condition = length(var.cidr_entrada_https) > 0 && alltrue([
      for cidr in var.cidr_entrada_https :
      can(cidrnetmask(cidr)) && cidr != "0.0.0.0/0" && try(cidrhost(cidr, 0) == split("/", cidr)[0], false)
    ])
    error_message = "Indique al menos un CIDR IPv4 autorizado y alineado; no se admite el rango IPv4 universal."
  }
}

variable "configuracion_api" {
  description = "Configuración aprobada para instanciar el backend en ECS; null mantiene ECS sin recursos."
  type = object({
    imagen_tag           = string
    certificado_tls_arn  = string
    origen_frontend      = string
    cpu_tarea            = number
    memoria_tarea        = number
    cantidad_deseada     = number
    retencion_logs_dias  = number
    database_provider    = string
    auth_provider        = string
    aurora_secret_arn    = optional(string, "")
    aurora_ssl_root_cert = optional(string, "/app/certs/rds-global-bundle.pem")
    secretos_arn = object({
      SUPABASE_DB_URL             = optional(string)
      SUPABASE_DB_USERNAME        = optional(string)
      SUPABASE_DB_PASSWORD        = optional(string)
      SUPABASE_MIGRATION_USERNAME = optional(string)
      SUPABASE_MIGRATION_PASSWORD = optional(string)
      JWT_SECRET                  = string
    })
  })
  default = null

  validation {
    condition     = var.configuracion_api == null || contains(["supabase", "aurora"], var.configuracion_api.database_provider)
    error_message = "DATABASE_PROVIDER debe ser supabase o aurora."
  }

  validation {
    condition     = var.configuracion_api == null || contains(["local", "cognito"], var.configuracion_api.auth_provider)
    error_message = "AUTH_PROVIDER debe ser local o cognito."
  }

  validation {
    condition = var.configuracion_api == null || var.configuracion_api.database_provider != "aurora" || (
      var.configuracion_aurora != null && length(var.configuracion_api.aurora_secret_arn) > 0 && length(var.configuracion_api.aurora_ssl_root_cert) > 0
    )
    error_message = "Aurora requiere su módulo, el ARN de un secreto de aplicación y una ruta CA legible dentro del contenedor."
  }

  validation {
    condition     = var.configuracion_api == null || var.configuracion_api.auth_provider != "cognito" || var.configuracion_cognito != null
    error_message = "AUTH_PROVIDER=cognito requiere configuracion_cognito."
  }
}

variable "configuracion_aurora" {
  description = "Parámetros aprobados de Aurora; null mantiene el módulo de base de datos sin recursos."
  type = object({
    version_motor                            = string
    nombre_base_datos                        = string
    usuario_administrador                    = string
    puerto_postgresql                        = optional(number, 5432)
    clase_instancia_writer                   = string
    clase_instancia_reader                   = string
    retencion_backups_dias                   = number
    ventana_backup                           = string
    ventana_mantenimiento                    = string
    exportaciones_logs                       = list(string)
    aplicar_cambios_inmediatamente           = bool
    permitir_actualizacion_mayor             = bool
    actualizar_version_menor_automaticamente = bool
    prioridad_promocion_reader               = number
    identificador_snapshot_final             = string
  })
  default = null
}

variable "configuracion_cognito" {
  description = "Parámetros aprobados para Cognito; null mantiene el módulo sin recursos."
  type = object({
    nombre_user_pool       = string
    nombre_cliente         = string
    atributos_usuario      = list(string)
    atributos_verificados  = list(string)
    configuracion_mfa      = string
    proteccion_eliminacion = string
    politica_contrasenas = object({
      longitud_minima        = number
      requiere_minusculas    = bool
      requiere_numeros       = bool
      requiere_simbolos      = bool
      requiere_mayusculas    = bool
      vigencia_temporal_dias = number
    })
    flujos_autenticacion        = list(string)
    flujos_oauth                = list(string)
    alcances_oauth              = list(string)
    proveedores_identidad       = list(string)
    urls_callback               = list(string)
    urls_cierre_sesion          = list(string)
    validez_token_acceso        = number
    validez_token_id            = number
    validez_token_actualizacion = number
    unidad_token_acceso         = string
    unidad_token_id             = string
    unidad_token_actualizacion  = string
  })
  default = null
}
