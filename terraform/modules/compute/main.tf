resource "aws_ecr_repository" "api" {
  name                 = "${var.nombre_proyecto}/${var.entorno}/api"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
    Tipo     = "repositorio-imagenes"
  }
}

resource "aws_cloudwatch_log_group" "api" {
  name              = "/ecs/${var.nombre_proyecto}/${var.entorno}/api"
  retention_in_days = var.retencion_logs_dias

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_ecs_cluster" "principal" {
  name = "${var.nombre_proyecto}-${var.entorno}"

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_iam_role" "ejecucion_tarea" {
  name = "${var.nombre_proyecto}-${var.entorno}-ecs-ejecucion"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-ecs-ejecucion"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_iam_role_policy" "permisos_base_ejecucion" {
  name = "${var.nombre_proyecto}-${var.entorno}-ecs-ejecucion"
  role = aws_iam_role.ejecucion_tarea.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ObtenerTokenEcr"
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Sid      = "DescargarImagenApi"
        Effect   = "Allow"
        Action   = ["ecr:BatchCheckLayerAvailability", "ecr:GetDownloadUrlForLayer", "ecr:BatchGetImage"]
        Resource = aws_ecr_repository.api.arn
      },
      {
        Sid      = "PublicarLogsApi"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.api.arn}:*"
      }
    ]
  })
}

data "aws_prefix_list" "s3" {
  name = "com.amazonaws.${var.aws_region}.s3"
}

locals {
  secretos_ejecucion = concat(
    [var.secretos_arn.JWT_SECRET],
    var.database_provider == "supabase" ? [
      var.secretos_arn.SUPABASE_DB_URL,
      var.secretos_arn.SUPABASE_DB_USERNAME,
      var.secretos_arn.SUPABASE_DB_PASSWORD,
      var.secretos_arn.SUPABASE_MIGRATION_USERNAME,
      var.secretos_arn.SUPABASE_MIGRATION_PASSWORD
    ] : []
  )
}

resource "aws_iam_role_policy" "lectura_secretos" {
  name = "${var.nombre_proyecto}-${var.entorno}-lectura-secretos"
  role = aws_iam_role.ejecucion_tarea.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "LeerSecretosDeConfiguracionDelBackend"
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = local.secretos_ejecucion
    }]
  })
}

resource "aws_iam_role" "tarea" {
  name = "${var.nombre_proyecto}-${var.entorno}-ecs-tarea"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-ecs-tarea"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_iam_role_policy" "secreto_aurora_runtime" {
  count = var.database_provider == "aurora" ? 1 : 0

  name = "${var.nombre_proyecto}-${var.entorno}-aurora-runtime"
  role = aws_iam_role.tarea.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = var.aurora_secret_arn
    }]
  })
}

resource "aws_security_group" "endpoints_servicio" {
  name        = "${var.nombre_proyecto}-${var.entorno}-endpoints-servicio"
  description = "HTTPS desde la API hacia los endpoints privados requeridos por Fargate."
  vpc_id      = var.id_vpc

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-endpoints-servicio"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_vpc_security_group_ingress_rule" "api_a_endpoints" {
  security_group_id            = aws_security_group.endpoints_servicio.id
  description                  = "HTTPS desde las tareas privadas de la API."
  referenced_security_group_id = var.id_grupo_aplicacion
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "api_a_endpoints" {
  security_group_id            = var.id_grupo_aplicacion
  description                  = "HTTPS únicamente hacia los endpoints privados del servicio."
  referenced_security_group_id = aws_security_group.endpoints_servicio.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "api_a_s3" {
  security_group_id = var.id_grupo_aplicacion
  description       = "HTTPS hacia el prefijo regional S3 para descargar capas de imágenes ECR."
  prefix_list_id    = data.aws_prefix_list.s3.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_endpoint" "servicios_interfaz" {
  for_each = toset(concat(["ecr.api", "ecr.dkr", "logs", "secretsmanager"], var.auth_provider == "cognito" ? ["cognito-idp"] : []))

  vpc_id              = var.id_vpc
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.ids_subredes_privadas_aplicaciones
  security_group_ids  = [aws_security_group.endpoints_servicio.id]
  private_dns_enabled = true

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-${replace(each.value, ".", "-")}"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.id_vpc
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.ids_tablas_rutas_privadas_aplicaciones

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-s3-gateway"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_lb" "api" {
  name               = "${var.nombre_proyecto}-${var.entorno}-api"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.id_grupo_balanceador]
  subnets            = var.ids_subredes_publicas

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_lb_target_group" "api" {
  name        = "${var.nombre_proyecto}-${var.entorno}-api"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.id_vpc

  health_check {
    enabled             = true
    path                = "/actuator/health"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.api.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.certificado_tls_arn
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.api.arn
  }
}

resource "aws_ecs_task_definition" "api" {
  family                   = "${var.nombre_proyecto}-${var.entorno}-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu_tarea
  memory                   = var.memoria_tarea
  execution_role_arn       = aws_iam_role.ejecucion_tarea.arn
  task_role_arn            = aws_iam_role.tarea.arn

  container_definitions = jsonencode([
    {
      name      = "api"
      image     = "${aws_ecr_repository.api.repository_url}:${var.imagen_tag}"
      essential = true
      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
          protocol      = "tcp"
        }
      ]
      environment = [
        { name = "SERVER_PORT", value = "8080" },
        { name = "FRONTEND_ORIGIN", value = var.origen_frontend },
        { name = "AWS_REGION", value = var.aws_region },
        { name = "DATABASE_PROVIDER", value = var.database_provider },
        { name = "AUTH_PROVIDER", value = var.auth_provider },
        { name = "COGNITO_REGION", value = var.cognito_region },
        { name = "COGNITO_USER_POOL_ID", value = var.cognito_user_pool_id },
        { name = "COGNITO_APP_CLIENT_ID", value = var.cognito_app_client_id },
        { name = "AURORA_SECRET_ARN", value = var.aurora_secret_arn },
        { name = "AURORA_SSL_ROOT_CERT", value = var.aurora_ssl_root_cert },
        { name = "AURORA_DB_HOST", value = var.aurora_db_host },
        { name = "AURORA_DB_PORT", value = var.aurora_db_port },
        { name = "AURORA_DB_NAME", value = var.aurora_db_name }
      ]
      secrets = concat(
        var.database_provider == "supabase" ? [
          { name = "SUPABASE_DB_URL", valueFrom = var.secretos_arn.SUPABASE_DB_URL },
          { name = "SUPABASE_DB_USERNAME", valueFrom = var.secretos_arn.SUPABASE_DB_USERNAME },
          { name = "SUPABASE_DB_PASSWORD", valueFrom = var.secretos_arn.SUPABASE_DB_PASSWORD },
          { name = "SUPABASE_MIGRATION_USERNAME", valueFrom = var.secretos_arn.SUPABASE_MIGRATION_USERNAME },
          { name = "SUPABASE_MIGRATION_PASSWORD", valueFrom = var.secretos_arn.SUPABASE_MIGRATION_PASSWORD }
        ] : [],
        [{ name = "JWT_SECRET", valueFrom = var.secretos_arn.JWT_SECRET }]
      )
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.api.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "api"
        }
      }
    }
  ])

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_ecs_service" "api" {
  name            = "${var.nombre_proyecto}-${var.entorno}-api"
  cluster         = aws_ecs_cluster.principal.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = var.cantidad_deseada
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.ids_subredes_privadas_aplicaciones
    security_groups  = [var.id_grupo_aplicacion]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.api.arn
    container_name   = "api"
    container_port   = 8080
  }

  depends_on = [aws_lb_listener.https, aws_iam_role_policy.permisos_base_ejecucion, aws_iam_role_policy.lectura_secretos, aws_iam_role_policy.secreto_aurora_runtime]

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-api"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}
