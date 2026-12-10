provider "aws" {
  region = var.aws_region
}

module "kinesis_demo" {
  source = "../../modules/kinesis-video"

  flujos = {
    (var.nombre_flujo) = {
      retencion_horas    = var.retencion_horas
      nombre_dispositivo = var.nombre_dispositivo
      tipo_media         = var.tipo_media
      id_clave_kms       = var.id_clave_kms
    }
  }

  etiquetas = {
    Proyecto   = "LMS-GRUPO8"
    Entorno    = "demostracion"
    Gestionado = "Terraform"
    Proposito  = "KinesisVideoDemo"
  }
}
