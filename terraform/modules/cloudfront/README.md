# Distribución CloudFront del frontend

El módulo publica el origen S3 privado por HTTPS, crea Origin Access Control con firma SigV4 y restringe la política del bucket a la distribución creada. La distribución redirige HTTP a HTTPS, habilita IPv6, solo acepta GET/HEAD y asocia la Web ACL proporcionada.

El certificado ACM, los nombres DNS, la clase de precio y la política de TTL deben recibirse como parámetros aprobados. CloudFront requiere que el certificado ACM asociado esté en `us-east-1`. El módulo no carga artefactos del frontend ni configura una estrategia de fallback SPA.
