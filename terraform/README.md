# Infraestructura de red de LMSIAC

Terraform administra la VPC, las subredes, las rutas, los NAT Gateway, los grupos de seguridad y la capa de ejecución del backend definida para el entorno `dev`. La configuración se ejecuta desde `terraform/environments/dev` y compone los módulos `networking`, `security` y `compute`.

## Topología de red

- Una VPC IPv4 con resolución y nombres DNS habilitados.
- Dos subredes públicas, cada una en una zona de disponibilidad. La tabla pública envía el tráfico IPv4 externo al Internet Gateway.
- Dos subredes privadas para aplicaciones, una por zona. Cada subred tiene su propia tabla de rutas y utiliza el NAT Gateway de la misma zona.
- Un NAT Gateway público y una Elastic IP por zona de disponibilidad. Cada NAT Gateway se ubica en la subred pública correspondiente.
- Dos subredes privadas de datos asociadas a una tabla independiente sin rutas de salida a Internet.
- Security Groups que limitan la entrada HTTPS al CIDR institucional configurado y el tráfico entre balanceador, API y PostgreSQL.

El uso de NAT Gateway por zona evita que el tráfico de una subred de aplicaciones dependa de un NAT alojado en otra zona. AWS factura cada NAT Gateway por hora de disponibilidad y por volumen procesado; pueden aplicar cargos adicionales de transferencia de datos y de direcciones IPv4 públicas. El costo de esta topología debe evaluarse para la región y el consumo previstos antes de desplegarla. Consulte la [guía de disponibilidad y enrutamiento de NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-pricing.html) y los [precios de Amazon VPC](https://aws.amazon.com/vpc/pricing/).

Las rutas privadas habilitan el camino de red hacia Internet mediante NAT, pero no amplían las reglas de Security Groups. El Security Group de la API actualmente permite egreso únicamente hacia PostgreSQL por TCP 5432; para habilitar destinos externos se requieren destinos y puertos expresamente aprobados.

## Requisitos de herramientas

La configuración requiere Terraform `>= 1.16.5` y el proveedor `hashicorp/aws` con la restricción `~> 6.75.0`. `environments/dev/.terraform.lock.hcl` fija la versión seleccionada y sus sumas de verificación.

## Variables de `dev`

`environments/dev/terraform.tfvars.example` contiene los valores configurados para `dev`. Confirme la región, las zonas de disponibilidad y los bloques CIDR con la asignación aprobada para la cuenta y la institución antes de planificar. El CIDR de entrada HTTPS es obligatorio y debe agregarse al archivo local de variables con el rango autorizado; no se incorpora un rango operativo ficticio en el repositorio.

| Variable | Función |
|---|---|
| `nombre_proyecto` | Identifica los recursos del proyecto mediante etiquetas y nombres. |
| `entorno` | Identifica el entorno de despliegue. |
| `aws_region` | Determina la región del proveedor AWS. |
| `cidr_vpc` | Define el bloque IPv4 de la VPC. |
| `zonas_disponibilidad` | Define las dos zonas utilizadas por las subredes y los NAT Gateway. |
| `cidr_subredes_publicas` | Define las dos subredes públicas. |
| `cidr_subredes_privadas_aplicaciones` | Define las dos subredes privadas de aplicaciones. |
| `cidr_subredes_privadas_datos` | Define las dos subredes privadas de datos. |
| `cidr_entrada_https` | Define uno o más CIDR IPv4 autorizados para acceder al balanceador por TCP 443; rechaza `0.0.0.0/0`. |

Las validaciones comprueban el formato y alineación IPv4, dos zonas distintas de la región, la contención de subredes en la VPC y la ausencia de solapamientos entre las seis subredes.

## Salidas

El entorno expone los identificadores y CIDR de la VPC y sus subredes, el Internet Gateway, las tablas de rutas y los grupos de seguridad. `nat_por_zona` agrupa por zona los identificadores de la subred, tabla de rutas, NAT Gateway y Elastic IP, además de la dirección IPv4 pública.

## Security Groups

El módulo `security` implementa los flujos TCP 443 hacia el balanceador, TCP 8080 entre balanceador y API y TCP 5432 entre API y PostgreSQL. La API solo tiene egreso a PostgreSQL; los datos no tienen una regla de salida. No hay reglas de entrada desde `0.0.0.0/0` ni acceso SSH o RDP. Consulte [`modules/security/README.md`](modules/security/README.md) para los límites y decisiones institucionales de NACL, IAM, KMS y WAF.

## Cómputo del backend

El módulo [`compute`](modules/compute/README.md) crea el repositorio ECR, el clúster y servicio ECS Fargate del backend, la definición de tarea, el Application Load Balancer HTTPS, CloudWatch Logs y los endpoints privados requeridos para obtener imágenes, secretos y registros. El balanceador ocupa las subredes públicas; las tareas usan las dos subredes privadas de aplicaciones y el Security Group existente. El frontend no se configura como contenedor porque el repositorio no contiene un Dockerfile para ese componente.

La imagen etiquetada debe existir en ECR antes de iniciar el servicio. El certificado ACM, origen HTTPS, capacidad de tarea, cantidad de réplicas, retención de logs y ARN de Secrets Manager se suministran como entradas requeridas, sin valores operativos ficticios. La aplicación ejecuta Flyway al arrancar; solo debe recibir una URL y credenciales PostgreSQL aprobadas para la capa de datos. No se incluye una base de datos en este módulo.

## Validación local

Desde la raíz:

```powershell
terraform fmt -check -recursive
```

Desde `terraform/environments/dev`:

```powershell
terraform init -backend=false
terraform validate
terraform test
```

Las pruebas Terraform utilizan un proveedor simulado y no crean recursos. Un plan AWS requiere una configuración local con los CIDR autorizados y credenciales válidas; no almacene credenciales en el repositorio. Revise la cuenta, región, costos y cambios antes de cualquier despliegue. No ejecute `terraform apply` sin autorización expresa.
