resource "aws_vpc" "principal" {
  cidr_block           = var.cidr_vpc
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-vpc"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_internet_gateway" "principal" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-internet-gateway"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "internet-gateway"
  }
}

resource "aws_subnet" "publica" {
  count = 2

  vpc_id                  = aws_vpc.principal.id
  availability_zone       = var.zonas_disponibilidad[count.index]
  cidr_block              = var.cidr_subredes_publicas[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-publica-${count.index + 1}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "publica"
  }
}

resource "aws_subnet" "privada_aplicaciones" {
  count = 2

  vpc_id            = aws_vpc.principal.id
  availability_zone = var.zonas_disponibilidad[count.index]
  cidr_block        = var.cidr_subredes_privadas_aplicaciones[count.index]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-aplicaciones-${count.index + 1}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "privada-aplicaciones"
  }
}

resource "aws_subnet" "privada_datos" {
  count = 2

  vpc_id            = aws_vpc.principal.id
  availability_zone = var.zonas_disponibilidad[count.index]
  cidr_block        = var.cidr_subredes_privadas_datos[count.index]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-datos-${count.index + 1}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "privada-datos"
  }
}

output "id_vpc" {
  description = "Identificador de la VPC creada para el entorno."
  value       = aws_vpc.principal.id
}

output "cidr_vpc" {
  description = "Bloque CIDR IPv4 de la VPC creada."
  value       = aws_vpc.principal.cidr_block
}

output "nombre_vpc" {
  description = "Nombre asignado a la VPC mediante la etiqueta Name."
  value       = aws_vpc.principal.tags["Name"]
}
