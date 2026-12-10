# Grupos de seguridad de LMSIAC

El módulo define controles de red para las capas de balanceador de entrada, API y PostgreSQL. El entorno `dev` entrega el ID de VPC desde el módulo `networking`. Este módulo administra grupos de seguridad; los servicios de balanceador, cómputo y base de datos se definen en sus módulos de servicio correspondientes.

## Reglas implementadas

| Grupo | Entrada | Salida |
|---|---|---|
| Balanceador | TCP 443 desde los bloques IPv4 de `cidr_entrada_https`. | TCP 8080 hacia el grupo de la aplicación. |
| Aplicación | TCP 8080 solo desde el grupo del balanceador. | TCP 5432 solo hacia el grupo de datos. |
| Datos | TCP 5432 solo desde el grupo de la aplicación. | Ninguna regla de salida. |

Las reglas se administran con recursos individuales `aws_vpc_security_group_ingress_rule` y `aws_vpc_security_group_egress_rule`, sin combinar reglas en línea en `aws_security_group`. El proveedor de AWS para Terraform elimina la regla de salida amplia predeterminada al crear cada grupo. Las respuestas a conexiones permitidas se benefician del carácter con estado de los Security Groups. Consulte la [documentación del recurso `aws_security_group`](https://registry.terraform.io/providers/hashicorp/aws/6.75.0/docs/resources/security_group) para conocer el comportamiento del proveedor.

## Entradas y salidas

El módulo recibe `id_vpc`, `nombre_proyecto`, `entorno` y `cidr_entrada_https`. Este último es obligatorio, acepta una o más redes IPv4 CIDR alineadas y rechaza el rango IPv4 universal. No tiene un valor predeterminado. En `environments/dev/terraform.tfvars.example` se deja una instrucción, no una dirección inventada: antes de planificar, el administrador debe agregar el bloque autorizado por la institución o el laboratorio.

Se exponen `id_grupo_balanceador`, `id_grupo_aplicacion` e `id_grupo_datos` para que servicios futuros puedan asociarse a los grupos apropiados.

## Límites de arquitectura

- **NACL:** el filtrado de red de este diseño se implementa con Security Groups con estado. Una NACL es sin estado y requiere una matriz de puertos efímeros y flujos de cada servicio; esa política debe definirse antes de asociar NACL a las subredes.
- **IAM:** este módulo no crea roles de ejecución. La política IAM depende del servicio de cómputo que ejecute la API, su principal de confianza y las acciones AWS que necesite. Esos elementos deben quedar definidos antes de crear el rol.
- **KMS:** el módulo no crea claves administradas por el cliente. La selección de la clave depende de los recursos que deban cifrarse, sus políticas de acceso y los requisitos de rotación y costo.
- **WAF:** la protección WAF requiere elegir un Application Load Balancer o una distribución CloudFront y definir el alcance regional o global, las reglas y el presupuesto.
- **Egreso de la API:** está limitado a PostgreSQL. Los servicios externos, la descarga de paquetes y las APIs de AWS requieren destinos de red explícitos. El NAT de Networking se crea únicamente si `nat_gateway_habilitado` es `true`.

## Pruebas de validación

Desde `terraform/environments/dev`, ejecute `terraform test`. Las pruebas usan un proveedor AWS simulado: aceptan un CIDR IPv4 válido y rechazan el rango IPv4 universal, una cadena malformada y una lista vacía. `198.51.100.0/24` aparece únicamente como bloque de documentación reservado dentro de la prueba automatizada; no representa una red autorizada del usuario ni debe copiarse como configuración operativa.

La inspección de reglas confirma únicamente HTTPS por TCP 443 al grupo del balanceador, TCP 8080 entre balanceador y aplicación y TCP 5432 entre aplicación y datos. PostgreSQL no tiene regla de entrada desde CIDR ni salida configurada. No se habilitan SSH ni RDP.

## Límites de la validación

Las validaciones de esta rama se registran en el historial de cambios y no se presentan como ejecutadas en cada revisión posterior. Para planificar, cree un archivo local de variables a partir de `environments/dev/terraform.tfvars.example`, confirme la región y los bloques CIDR asignados, e incluya el CIDR HTTPS autorizado. El proveedor AWS requiere credenciales configuradas en el entorno local para consultar y planificar recursos; no almacene esas credenciales en el repositorio. No se ejecuta `terraform apply` como parte de las validaciones automatizadas.
