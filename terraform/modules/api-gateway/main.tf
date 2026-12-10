resource "aws_security_group" "vpc_link" {
  name        = "${var.nombre_proyecto}-${var.entorno}-api-vpc-link"
  description = "Egreso TLS del VPC Link hacia el listener HTTPS del ALB."
  vpc_id      = var.id_vpc

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api-vpc-link"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_vpc_security_group_egress_rule" "vpc_link_a_alb" {
  security_group_id            = aws_security_group.vpc_link.id
  description                  = "HTTPS hacia el Security Group del ALB privado de integración."
  referenced_security_group_id = var.id_grupo_balanceador
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_desde_vpc_link" {
  security_group_id            = var.id_grupo_balanceador
  description                  = "HTTPS desde el Security Group del VPC Link de API Gateway."
  referenced_security_group_id = aws_security_group.vpc_link.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_apigatewayv2_vpc_link" "api" {
  name               = "${var.nombre_proyecto}-${var.entorno}-api-vpc-link"
  subnet_ids         = var.ids_subredes_privadas_aplicaciones
  security_group_ids = [aws_security_group.vpc_link.id]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api-vpc-link"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_apigatewayv2_api" "http" {
  name          = "${var.nombre_proyecto}-${var.entorno}-http-api"
  protocol_type = "HTTP"
  description   = "HTTP API con integración privada hacia el backend LMS por VPC Link."

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-http-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.http.id
  name             = "${var.nombre_proyecto}-${var.entorno}-cognito-jwt"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [var.audiencia_jwt_cognito]
    issuer   = var.emisor_jwt_cognito
  }
}

resource "aws_apigatewayv2_integration" "alb" {
  api_id                 = aws_apigatewayv2_api.http.id
  integration_type       = "HTTP_PROXY"
  integration_method     = "ANY"
  integration_uri        = var.arn_listener_https_alb
  connection_type        = "VPC_LINK"
  connection_id          = aws_apigatewayv2_vpc_link.api.id
  payload_format_version = "1.0"

  tls_config {
    server_name_to_verify = var.nombre_servidor_tls_alb
  }
}

resource "aws_apigatewayv2_route" "backend" {
  api_id             = aws_apigatewayv2_api.http.id
  route_key          = var.clave_ruta
  target             = "integrations/${aws_apigatewayv2_integration.alb.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
}

resource "aws_apigatewayv2_stage" "api" {
  api_id      = aws_apigatewayv2_api.http.id
  name        = var.nombre_etapa
  auto_deploy = true

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-${var.nombre_etapa}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}
