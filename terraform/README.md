# Red de LMSIAC con Terraform

Este directorio define la red de AWS del proyecto. La configuración del entorno de desarrollo se ejecuta desde `terraform/environments/dev` y reutiliza el módulo `terraform/modules/networking`.

El entorno `dev` también conecta el módulo de grupos de seguridad descrito en [`modules/security/README.md`](modules/security/README.md).

## Componentes

- Una VPC IPv4 con soporte DNS y nombres DNS habilitados.
- Dos subredes públicas, distribuidas en las dos zonas de disponibilidad configuradas. Asignan direcciones IPv4 públicas automáticamente y usan la tabla de rutas pública, que dirige el tráfico `0.0.0.0/0` al Internet Gateway.
- Dos subredes privadas para aplicaciones, una por zona. Comparten una tabla de rutas privada; cuando el NAT Gateway está habilitado, esta tabla dirige el tráfico `0.0.0.0/0` al NAT.
- Dos subredes privadas para datos, una por zona. Usan una tabla de rutas independiente y no reciben una ruta de salida a Internet.
- Un Internet Gateway asociado a la VPC.
- Un NAT Gateway público opcional con una dirección IP elástica. Está desactivado por defecto y, al habilitarlo, se ubica en la primera subred pública. Las dos subredes de aplicaciones comparten ese NAT; el tráfico de la segunda zona puede cruzar zonas y el NAT es un punto único de disponibilidad. Considere ese coste y limitación antes de habilitarlo.

El módulo etiqueta los recursos con `Name`, `Proyecto` y `Entorno`; también agrega `Tipo` a los recursos de red cuando corresponde. La configuración `dev` está identificada como `lmsiac` y usa actualmente la región `us-east-1` con el plan CIDR del archivo `environments/dev/terraform.tfvars.example`. Antes de generar un plan o desplegar, el responsable de la cuenta debe verificar que la región y los bloques CIDR coincidan con las asignaciones autorizadas.

## Requisitos de versión

La configuración requiere Terraform `>= 1.16.5` y el proveedor oficial `hashicorp/aws` con la restricción `~> 6.75.0`. El archivo `environments/dev/.terraform.lock.hcl` conserva la selección exacta y sus sumas de verificación. La región del proveedor se toma de `aws_region`.

## Variables

Las variables se declaran en `modules/networking/variables.tf` y se exponen desde `environments/dev/variables.tf`. `environments/dev/terraform.tfvars.example` registra los valores de configuración de `dev`:

| Variable | Uso |
|---|---|
| `nombre_proyecto` | Prefijo para identificar los recursos. |
| `entorno` | Identificador del entorno. |
| `aws_region` | Región configurada para el proveedor AWS. |
| `cidr_vpc` | Bloque IPv4 de la VPC. |
| `zonas_disponibilidad` | Dos zonas distintas de la región, en el orden usado por las subredes. |
| `cidr_subredes_publicas` | Dos bloques IPv4 de subredes públicas. |
| `cidr_subredes_privadas_aplicaciones` | Dos bloques IPv4 de subredes de aplicaciones. |
| `cidr_subredes_privadas_datos` | Dos bloques IPv4 de subredes de datos. |
| `nat_gateway_habilitado` | Activa el NAT Gateway y la ruta de salida de aplicaciones; predeterminado `false`. |

Terraform valida el formato y alineación IPv4, la cantidad de dos zonas y subredes por grupo, la pertenencia de las subredes al CIDR de la VPC y la ausencia de solapamientos entre las seis subredes.

## Salidas

El módulo `security` define grupos separados para balanceador, aplicación y datos. Solo permite los flujos HTTPS 443, balanceador a API 8080 y API a PostgreSQL 5432; la API solo tiene egreso hacia el grupo de datos y el grupo de datos no tiene reglas de salida. Consulte [`modules/security/README.md`](modules/security/README.md) para la política y los requisitos arquitectónicos de NACL, IAM, KMS y WAF.

El módulo y el entorno `dev` exponen:

- `id_vpc`, `cidr_vpc` y `nombre_vpc`.
- `id_internet_gateway`.
- Identificadores y CIDR de los grupos de subredes públicas, privadas de aplicaciones y privadas de datos.
- Identificadores de las tablas de rutas pública y privadas.
- `nat_gateway_habilitado` e `id_nat_gateway`; el identificador es `null` cuando el NAT está desactivado.

## Formato y validación

Desde la raíz del repositorio:

```powershell
terraform fmt -recursive
```

Desde `terraform/environments/dev`:

```powershell
terraform init -backend=false
terraform validate
Copy-Item terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars y confirme región, CIDR de subredes y CIDR HTTPS autorizado.
terraform plan -refresh=false
terraform test
```

La inicialización, validación y pruebas con el proveedor simulado no crean infraestructura. Antes de planificar, confirme que la región y los bloques CIDR de `terraform.tfvars` corresponden a la asignación aprobada para la cuenta y la institución. El proveedor AWS puede requerir credenciales locales para generar el plan; no almacene credenciales en este repositorio. No ejecute `terraform apply` sin revisión y autorización para la cuenta objetivo.

El NAT Gateway se crea cuando `nat_gateway_habilitado` es `true`; el valor actual del entorno `dev` es `false`. La topología de una sola zona para el NAT compartido debe compararse con los requisitos aprobados de disponibilidad, transferencia entre zonas y costo antes de habilitarlo.
