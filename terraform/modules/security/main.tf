resource "aws_security_group" "balanceador" {
  name        = "${var.nombre_proyecto}-${var.entorno}-balanceador"
  description = "Acceso HTTPS al balanceador y comunicación con la aplicación."
  vpc_id      = var.id_vpc

  ingress = []
  egress  = []

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-balanceador"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "balanceador"
  }
}

resource "aws_security_group" "aplicacion" {
  name        = "${var.nombre_proyecto}-${var.entorno}-aplicacion"
  description = "Acceso a la API únicamente desde el balanceador y salida hacia PostgreSQL."
  vpc_id      = var.id_vpc

  ingress = []
  egress  = []

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-aplicacion"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "aplicacion"
  }
}

resource "aws_security_group" "datos" {
  name        = "${var.nombre_proyecto}-${var.entorno}-datos"
  description = "Acceso a PostgreSQL únicamente desde la aplicación."
  vpc_id      = var.id_vpc

  ingress = []
  egress  = []

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-datos"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "datos"
  }
}

resource "aws_vpc_security_group_ingress_rule" "balanceador_https" {
  for_each = toset(var.cidr_entrada_https)

  security_group_id = aws_security_group.balanceador.id
  description       = "Acceso HTTPS desde el bloque IPv4 autorizado."
  cidr_ipv4         = each.value
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "balanceador_a_aplicacion" {
  security_group_id            = aws_security_group.balanceador.id
  description                  = "Tráfico TCP del balanceador hacia la API en el puerto 8080."
  referenced_security_group_id = aws_security_group.aplicacion.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "aplicacion_desde_balanceador" {
  security_group_id            = aws_security_group.aplicacion.id
  description                  = "La API acepta tráfico únicamente desde el balanceador."
  referenced_security_group_id = aws_security_group.balanceador.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "aplicacion_a_datos" {
  security_group_id            = aws_security_group.aplicacion.id
  description                  = "La API se comunica con PostgreSQL."
  referenced_security_group_id = aws_security_group.datos.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "datos_desde_aplicacion" {
  security_group_id            = aws_security_group.datos.id
  description                  = "PostgreSQL acepta tráfico únicamente desde la aplicación."
  referenced_security_group_id = aws_security_group.aplicacion.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}
