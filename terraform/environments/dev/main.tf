provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "../../modules/networking"

  nombre_proyecto                     = var.nombre_proyecto
  entorno                             = var.entorno
  aws_region                          = var.aws_region
  cidr_vpc                            = var.cidr_vpc
  zonas_disponibilidad                = var.zonas_disponibilidad
  cidr_subredes_publicas              = var.cidr_subredes_publicas
  cidr_subredes_privadas_aplicaciones = var.cidr_subredes_privadas_aplicaciones
  cidr_subredes_privadas_datos        = var.cidr_subredes_privadas_datos
  nat_gateway_habilitado              = var.nat_gateway_habilitado
}
