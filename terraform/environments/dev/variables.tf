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

variable "imagen_api_tag" {
  description = "Etiqueta de la imagen del backend que se ejecutará en ECS."
  type        = string

  validation {
    condition     = length(trimspace(var.imagen_api_tag)) > 0 && !strcontains(var.imagen_api_tag, ":")
    error_message = "Indique una etiqueta de imagen no vacía, sin incluir dos puntos ni el nombre del repositorio."
  }
}

variable "certificado_tls_arn" {
  description = "ARN del certificado ACM regional que protegerá el listener HTTPS del balanceador."
  type        = string

  validation {
    condition     = can(regex("^arn:[^:]+:acm:[^:]+:[0-9]{12}:certificate/.+$", var.certificado_tls_arn))
    error_message = "Indique el ARN regional de un certificado ACM."
  }
}

variable "origen_frontend" {
  description = "Origen HTTPS del frontend autorizado por la configuración CORS del backend."
  type        = string

  validation {
    condition     = can(regex("^https://[^/]+$", var.origen_frontend))
    error_message = "El origen del frontend debe ser un origen HTTPS sin ruta."
  }
}

variable "cpu_tarea_api" {
  description = "Unidades de CPU Fargate asignadas a la tarea del backend."
  type        = number

  validation {
    condition     = var.cpu_tarea_api > 0
    error_message = "La CPU de la tarea debe ser un valor positivo admitido por Fargate."
  }
}

variable "memoria_tarea_api" {
  description = "Memoria en MiB asignada a la tarea del backend."
  type        = number

  validation {
    condition     = var.memoria_tarea_api > 0
    error_message = "La memoria de la tarea debe ser un valor positivo admitido por Fargate."
  }
}

variable "cantidad_deseada_api" {
  description = "Cantidad de tareas del backend que ECS debe mantener en ejecución."
  type        = number

  validation {
    condition     = var.cantidad_deseada_api >= 1 && floor(var.cantidad_deseada_api) == var.cantidad_deseada_api
    error_message = "La cantidad deseada debe ser un entero igual o mayor que uno."
  }
}

variable "retencion_logs_dias" {
  description = "Retención en días de los registros de ejecución del backend en CloudWatch Logs."
  type        = number

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.retencion_logs_dias)
    error_message = "La retención debe corresponder a un período admitido por CloudWatch Logs."
  }
}

variable "secreto_db_url_arn" {
  description = "ARN del secreto que contiene la URL JDBC de PostgreSQL dentro de la capa de datos."
  type        = string
  default     = ""
}

variable "secreto_db_usuario_arn" {
  description = "ARN del secreto que contiene el usuario de conexión de PostgreSQL."
  type        = string
  default     = ""
}

variable "secreto_db_contrasena_arn" {
  description = "ARN del secreto que contiene la contraseña de conexión de PostgreSQL."
  type        = string
  default     = ""
}

variable "secreto_migracion_usuario_arn" {
  description = "ARN del secreto que contiene el usuario de migraciones Flyway."
  type        = string
  default     = ""
}

variable "secreto_migracion_contrasena_arn" {
  description = "ARN del secreto que contiene la contraseña de migraciones Flyway."
  type        = string
  default     = ""
}

variable "secreto_jwt_arn" {
  description = "ARN del secreto que contiene la clave de firma JWT del backend."
  type        = string
}

variable "version_motor_aurora" {
  description = "Versión de Aurora PostgreSQL aprobada para el entorno dev."
  type        = string
}

variable "nombre_base_datos_aurora" {
  description = "Nombre aprobado de la base inicial del clúster Aurora."
  type        = string
}

variable "usuario_administrador_aurora" {
  description = "Usuario maestro inicial administrado por RDS mediante Secrets Manager."
  type        = string
}

variable "puerto_postgresql_aurora" {
  description = "Puerto de Aurora PostgreSQL; 5432 es la referencia técnica del motor."
  type        = number
  default     = 5432
}

variable "clase_instancia_writer_aurora" {
  description = "Clase aprobada para la instancia Writer de Aurora."
  type        = string
}

variable "clase_instancia_reader_aurora" {
  description = "Clase aprobada para la instancia Reader/Failover de Aurora."
  type        = string
}

variable "retencion_backups_aurora_dias" {
  description = "Retención aprobada en días para los backups automáticos de Aurora."
  type        = number
}

variable "ventana_backup_aurora" {
  description = "Ventana UTC aprobada para backups automáticos de Aurora."
  type        = string
}

variable "ventana_mantenimiento_aurora" {
  description = "Ventana UTC aprobada para mantenimiento de Aurora."
  type        = string
}

variable "exportaciones_logs_aurora" {
  description = "Tipos de logs de Aurora PostgreSQL que se exportarán a CloudWatch Logs."
  type        = list(string)
}

variable "aplicar_cambios_aurora_inmediatamente" {
  description = "Define si los cambios de Aurora se aplican inmediatamente o esperan mantenimiento."
  type        = bool
}

variable "permitir_actualizacion_mayor_aurora" {
  description = "Define si se permiten actualizaciones mayores del motor de Aurora."
  type        = bool
}

variable "actualizar_version_menor_aurora_automaticamente" {
  description = "Define si RDS aplica actualizaciones menores automáticamente a las instancias Aurora."
  type        = bool
}

variable "prioridad_promocion_reader_aurora" {
  description = "Prioridad aprobada de promoción de la instancia Reader durante failover, entre 0 y 15."
  type        = number
}

variable "identificador_snapshot_final_aurora" {
  description = "Identificador aprobado para el snapshot final si se elimina Aurora tras desactivar su protección."
  type        = string
}

variable "configuracion_frontend" {
  description = "Configuración aprobada para S3 privado, WAF, CloudFront y Route 53; null mantiene esta capa sin instanciar hasta contar con parámetros."
  type = object({
    nombre_bucket                = string
    dominios                     = list(string)
    nombres_registro             = list(string)
    tipos_registro               = set(string)
    id_zona_hospedada            = string
    arn_certificado_acm          = string
    clase_precio                 = string
    ttl_minimo                   = number
    ttl_predeterminado           = number
    ttl_maximo                   = number
    solicitudes_maximas_por_ip   = number
    prioridad_limite_solicitudes = number
    grupos_reglas_administradas = list(object({
      nombre       = string
      nombre_grupo = string
      proveedor    = string
      prioridad    = number
      solo_contar  = bool
    }))
  })
  default = null

  validation {
    condition     = var.configuracion_frontend == null || (length(var.configuracion_frontend.dominios) > 0 && length(var.configuracion_frontend.nombres_registro) > 0)
    error_message = "La capa frontend requiere al menos un dominio CloudFront y un nombre de registro DNS aprobado."
  }
}

variable "configuracion_cognito" {
  description = "Parámetros aprobados para Cognito; null mantiene el módulo sin instanciar hasta completar política de identidad."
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

variable "configuracion_api_gateway" {
  description = "Configuración de HTTP API privada con VPC Link, listener TLS y JWT Cognito; null mantiene la capa sin instanciar."
  type = object({
    nombre_servidor_tls_alb = string
    clave_ruta              = string
    nombre_etapa            = string
  })
  default = null

  validation {
    condition     = var.configuracion_api_gateway == null || var.configuracion_cognito != null
    error_message = "API Gateway requiere la configuración de Cognito para crear el autorizador JWT."
  }
}

variable "configuracion_eventbridge" {
  description = "Bus, reglas y destinos aprobados de EventBridge; null no instancia recursos."
  type = object({
    nombre_bus = string
    reglas     = map(object({ descripcion = string, patron_evento = optional(string), expresion_programacion = optional(string), habilitada = bool }))
    destinos   = optional(map(object({ regla = string, arn_destino = string, arn_rol = optional(string) })), {})
  })
  default = null
}

variable "configuracion_lambda" {
  description = "Paquetes, runtimes, handlers, roles y variables aprobados para Lambdas; null no instancia recursos."
  type = object({
    funciones            = map(object({ arn_rol_ejecucion = string, bucket_paquete = string, clave_paquete = string, version_paquete = optional(string), runtime = string, handler = string, timeout = number, memoria = number, publicar = bool, arquitecturas = list(string), variables_entorno = map(string) }))
    permisos_eventbridge = optional(map(object({ funcion = string, arn_regla = string })), {})
  })
  default = null
}

variable "configuracion_sns" {
  description = "Configuración aprobada del tópico y suscripciones SNS; null no instancia recursos."
  type        = object({ nombre = string, id_clave_kms = optional(string, ""), suscripciones = optional(map(object({ protocolo = string, endpoint = string })), {}) })
  default     = null
}

variable "configuracion_kinesis_video" {
  description = "Flujos Kinesis Video Streams y parámetros aprobados; null no instancia recursos."
  type        = object({ flujos = map(object({ retencion_horas = number, nombre_dispositivo = optional(string), tipo_media = optional(string), id_clave_kms = optional(string) })) })
  default     = null
}

variable "configuracion_backup" {
  description = "Plan AWS Backup con Aurora del entorno y bucket frontend opcional."
  type = object({
    nombre_vault               = string
    nombre_plan                = string
    nombre_regla               = string
    nombre_seleccion           = string
    arn_rol_backup             = string
    incluir_bucket             = bool
    arns_recursos_adicionales  = optional(set(string), [])
    programacion               = string
    ventana_inicio_minutos     = number
    ventana_completado_minutos = number
    backup_continuo            = bool
    retencion_dias             = number
    arn_clave_kms              = optional(string)
  })
  default = null

  validation {
    condition     = var.configuracion_backup == null || !var.configuracion_backup.incluir_bucket || var.configuracion_frontend != null
    error_message = "AWS Backup solo puede seleccionar el bucket frontend si configuracion_frontend estÃ¡ activa."
  }
}

variable "database_provider" {
  description = "Proveedor de datos utilizado por el backend ECS."
  type        = string
  default     = "supabase"

  validation {
    condition     = contains(["supabase", "aurora"], var.database_provider)
    error_message = "DATABASE_PROVIDER debe ser supabase o aurora."
  }
}

variable "auth_provider" {
  description = "Proveedor de autenticación utilizado por el backend ECS."
  type        = string
  default     = "local"

  validation {
    condition     = contains(["local", "cognito"], var.auth_provider)
    error_message = "AUTH_PROVIDER debe ser local o cognito."
  }

  validation {
    condition     = var.auth_provider != "cognito" || var.configuracion_cognito != null
    error_message = "AUTH_PROVIDER=cognito requiere configuracion_cognito."
  }
}

variable "aurora_secret_arn" {
  description = "ARN de un secreto de aplicación Aurora con credenciales runtime y Flyway."
  type        = string
  default     = ""

  validation {
    condition     = var.database_provider != "aurora" || length(trimspace(var.aurora_secret_arn)) > 0
    error_message = "DATABASE_PROVIDER=aurora requiere el ARN del secreto de aplicación."
  }
}

variable "aurora_ssl_root_cert" {
  description = "Ruta del bundle CA de RDS incluido en la imagen del backend."
  type        = string
  default     = "/app/certs/rds-global-bundle.pem"
}
