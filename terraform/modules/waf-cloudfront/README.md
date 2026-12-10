# AWS WAF para CloudFront

El módulo crea una Web ACL de alcance `CLOUDFRONT`, con acción predeterminada de permitir, grupos de reglas administradas proporcionados por configuración y una regla de límite de solicitudes por IP. Los grupos, modo de conteo, prioridades y límite son entradas explícitas; no se seleccionan reglas ni umbrales institucionales por defecto.

El recurso debe desplegarse con el proveedor AWS configurado en `us-east-1`, requisito de AWS para Web ACL asociadas a CloudFront. La distribución consume `arn_web_acl`.
