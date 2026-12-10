provider "aws" {
  region = var.aws_region
}

module "monitoreo" {
  source = "../../modules/monitoreo"

  aws_region                 = var.aws_region
  prefijo_nombre             = var.prefijo_nombre
  grupos_logs                = var.grupos_logs
  secciones                  = var.secciones
  nombre_dashboard           = var.nombre_dashboard
  periodo_dashboard_segundos = var.periodo_dashboard_segundos
  alarmas                    = var.alarmas
  arn_topic_sns              = var.arn_topic_sns
}
