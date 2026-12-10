# API Gateway y VPC Link

El módulo crea una HTTP API, VPC Link en las dos subredes privadas de aplicaciones y una integración HTTP proxy al listener HTTPS del ALB. El Security Group del VPC Link solo permite egreso TCP 443 al grupo del ALB; el grupo del balanceador recibe HTTPS desde ese grupo.

La ruta utiliza un JWT authorizer con el issuer y audiencia de Cognito. El nombre DNS del certificado del listener es obligatorio para verificar TLS. Esta integración de arquitectura no modifica la aplicación, el frontend ni su mecanismo actual de autenticación; no afirma compatibilidad funcional de extremo a extremo.
