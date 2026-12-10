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

resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-rutas-publicas"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "rutas-publicas"
  }
}

resource "aws_route" "publica_internet" {
  route_table_id         = aws_route_table.publica.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.principal.id
}

resource "aws_route_table_association" "publica" {
  count = 2

  subnet_id      = aws_subnet.publica[count.index].id
  route_table_id = aws_route_table.publica.id
}

resource "aws_route_table" "privada_aplicaciones" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-rutas-aplicaciones"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "rutas-privadas-aplicaciones"
  }
}

resource "aws_route_table_association" "privada_aplicaciones" {
  count = 2

  subnet_id      = aws_subnet.privada_aplicaciones[count.index].id
  route_table_id = aws_route_table.privada_aplicaciones.id
}

resource "aws_route_table" "privada_datos" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-rutas-datos"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "rutas-privadas-datos"
  }
}

resource "aws_route_table_association" "privada_datos" {
  count = 2

  subnet_id      = aws_subnet.privada_datos[count.index].id
  route_table_id = aws_route_table.privada_datos.id
}

resource "aws_eip" "nat" {
  count  = var.nat_gateway_habilitado ? 1 : 0
  domain = "vpc"

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-nat-eip"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "nat"
  }
}

resource "aws_nat_gateway" "principal" {
  count = var.nat_gateway_habilitado ? 1 : 0

  allocation_id     = aws_eip.nat[count.index].id
  subnet_id         = aws_subnet.publica[0].id
  connectivity_type = "public"

  depends_on = [aws_internet_gateway.principal]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-nat"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "nat"
  }
}

resource "aws_route" "privada_aplicaciones_nat" {
  count = var.nat_gateway_habilitado ? 1 : 0

  route_table_id         = aws_route_table.privada_aplicaciones.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.principal[count.index].id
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
