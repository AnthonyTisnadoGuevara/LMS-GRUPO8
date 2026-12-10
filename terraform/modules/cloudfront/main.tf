resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "${var.nombre_proyecto}-${var.entorno}-frontend-oac"
  description                       = "Acceso firmado de CloudFront al bucket privado del frontend."
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_cache_policy" "frontend" {
  name        = "${var.nombre_proyecto}-${var.entorno}-frontend-cache"
  comment     = "Política de caché configurable para los artefactos del frontend."
  default_ttl = var.ttl_predeterminado
  max_ttl     = var.ttl_maximo
  min_ttl     = var.ttl_minimo

  parameters_in_cache_key_and_forwarded_to_origin {
    cookies_config {
      cookie_behavior = "none"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "none"
    }
  }
}

resource "aws_cloudfront_distribution" "frontend" {
  enabled             = true
  comment             = "Frontend LMSIAC ${var.entorno}"
  default_root_object = "index.html"
  aliases             = var.dominios
  price_class         = var.clase_precio
  web_acl_id          = var.arn_web_acl
  is_ipv6_enabled     = true

  origin {
    domain_name              = var.dominio_bucket
    origin_id                = "s3-${var.id_bucket}"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }

  default_cache_behavior {
    target_origin_id       = "s3-${var.id_bucket}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = aws_cloudfront_cache_policy.frontend.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.arn_certificado_acm
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = {
    Name     = "${var.nombre_proyecto}-${var.entorno}-frontend"
    Proyecto = var.nombre_proyecto
    Entorno  = var.entorno
  }
}

resource "aws_s3_bucket_policy" "solo_cloudfront" {
  bucket = var.id_bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PermitirLecturaSoloDesdeLaDistribucionCloudFront"
      Effect    = "Allow"
      Principal = { Service = "cloudfront.amazonaws.com" }
      Action    = "s3:GetObject"
      Resource  = "${var.arn_bucket}/*"
      Condition = {
        StringEquals = {
          "AWS:SourceArn" = aws_cloudfront_distribution.frontend.arn
        }
      }
    }]
  })
}
