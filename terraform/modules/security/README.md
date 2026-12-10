# Seguridad de red de LMSIAC

El módulo `security` administra los Security Groups para las capas de balanceador, API y PostgreSQL. El módulo de Networking proporciona la VPC y las subredes. Los Security Groups se componen con reglas independientes y no mezclan reglas en línea con recursos `aws_vpc_security_group_ingress_rule` o `aws_vpc_security_group_egress_rule`.

## Flujos implementados

| Grupo | Entrada | Salida |
|---|---|---|
| Balanceador | TCP 443 desde los CIDR IPv4 autorizados en `cidr_entrada_https`. | TCP 8080 hacia el grupo de la API. |
| API | TCP 8080 desde el grupo del balanceador. | Puerto PostgreSQL configurable hacia el grupo de datos. |
| PostgreSQL | Puerto PostgreSQL configurable desde el grupo de la API. | Sin reglas de salida configuradas. |

`cidr_entrada_https` es obligatorio, acepta CIDR IPv4 alineados y rechaza el rango `0.0.0.0/0`. El puerto PostgreSQL se comparte con el módulo Aurora desde el entorno `dev`. El proyecto no configura SSH ni RDP. El tráfico de salida desde las subredes de datos tampoco tiene una ruta hacia Internet.

## NAT y egreso

Networking crea un NAT Gateway público y su Elastic IP en cada zona de disponibilidad. Cada subred privada de aplicaciones utiliza una tabla de rutas de su propia zona y envía su ruta IPv4 predeterminada al NAT local. El Security Group de la API conserva el egreso limitado a PostgreSQL; la ruta NAT no autoriza por sí misma el egreso de aplicaciones. Para permitir servicios externos se deben aprobar los destinos, puertos y protocolos necesarios y actualizar el Security Group con ese alcance.

Cada NAT Gateway genera cargos por hora disponible y por volumen procesado; se pueden sumar cargos de transferencia y de direcciones IPv4 públicas. Las tarifas dependen de la región y el uso. Revise [precios de NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-pricing.html) y [precios de Amazon VPC](https://aws.amazon.com/vpc/pricing/) antes de desplegar.

## Decisiones de seguridad y dependencias

| Componente | Estado en Terraform | Propuesta de arquitectura | Información institucional necesaria |
|---|---|---|---|
| NACL | No hay recursos NACL administrados por este módulo. | Definir controles por nivel de subred como defensa adicional a los Security Groups con estado; incluir reglas de retorno para puertos efímeros y aplicar mínimo privilegio. | Matriz de flujos por capa, rangos de puertos efímeros requeridos y decisión sobre reglas IPv4/IPv6. |
| IAM | No hay roles ni políticas de ejecución en esta rama. | Separar el rol de ejecución del servicio de cómputo del rol de despliegue; usar credenciales temporales y permisos mínimos sobre recursos identificados. | Servicio de cómputo, principal de confianza, servicios AWS utilizados, recursos objetivo y permisos de despliegue. |
| KMS | No hay claves administradas por el cliente ni políticas de claves en esta rama. | Cifrar los servicios de almacenamiento persistente con claves regionales conforme a clasificación de datos; separar administración de claves del uso por cargas de trabajo. | Servicios de almacenamiento, clasificación y retención de datos, responsables de claves, política de rotación y requisitos de auditoría. |
| WAF | No hay Web ACL ni recurso de balanceador en esta rama. | Asociar AWS WAFv2 con el punto de entrada web regional; definir reglas administradas, límites de solicitudes, excepciones y registro conforme al perfil de riesgo. | Tipo y alcance del punto de entrada (ALB o CloudFront), reglas aprobadas, umbrales, manejo de excepciones, destino de logs y presupuesto. |

Estos recursos requieren completar sus dependencias y parámetros institucionales. No se crean políticas IAM, claves KMS, NACL ni Web ACL con valores supuestos.

## Pruebas

Desde `terraform/environments/dev`, `terraform test` usa un proveedor AWS simulado. Las pruebas de `security.tftest.hcl` aceptan un CIDR de documentación reservado y rechazan el rango IPv4 universal, un formato malformado y una lista vacía. El rango reservado de prueba no es una configuración operativa ni una dirección autorizada.
