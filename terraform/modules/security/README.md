# Grupos de seguridad de LMSIAC

El módulo define controles de red para tres capas previstas: balanceador de entrada, API y PostgreSQL. El entorno `dev` entrega el ID de VPC desde el módulo `networking`; no se crean todavía un balanceador, servidores de aplicación ni una base administrada.

## Reglas implementadas

| Grupo | Entrada | Salida |
|---|---|---|
| Balanceador | TCP 443 desde los bloques IPv4 de `cidr_entrada_https`. | TCP 8080 hacia el grupo de la aplicación. |
| Aplicación | TCP 8080 solo desde el grupo del balanceador. | TCP 5432 solo hacia el grupo de datos. |
| Datos | TCP 5432 solo desde el grupo de la aplicación. | Ninguna regla de salida. |

Los grupos se crean con listas de entrada y salida vacías, y las reglas se administran con recursos individuales `aws_vpc_security_group_ingress_rule` y `aws_vpc_security_group_egress_rule`. No se declara salida irrestricta. Las respuestas a conexiones permitidas se benefician del carácter con estado de los Security Groups.

## Entradas y salidas

El módulo recibe `id_vpc`, `nombre_proyecto`, `entorno` y `cidr_entrada_https`. Este último es obligatorio, acepta una o más redes IPv4 CIDR alineadas y rechaza el rango IPv4 universal. No tiene un valor predeterminado. En `environments/dev/terraform.tfvars.example` se deja una instrucción, no una dirección inventada: antes de planificar, el administrador debe agregar el bloque autorizado por la institución o el laboratorio.

Se exponen `id_grupo_balanceador`, `id_grupo_aplicacion` e `id_grupo_datos` para que servicios futuros puedan asociarse a los grupos apropiados.

## Decisiones pendientes de arquitectura

- **NACL:** no se agrega por ahora. Las reglas existentes son Security Groups con estado. Una NACL es sin estado y requeriría definir rangos de puertos efímeros y necesidades de tráfico de cada servicio; duplicar reglas sin esa arquitectura podría bloquear respuestas legítimas.
- **IAM:** no se crean roles ni políticas. Aún no se ha seleccionado cómputo (por ejemplo, EC2, ECS o Lambda), por lo que no se puede fijar un principal de confianza ni los permisos mínimos de ejecución.
- **KMS:** no se crea una clave facturable sin definir primero qué recursos y datos deberán cifrarse con una clave administrada por el cliente.
- **WAF:** queda pendiente la definición de un Application Load Balancer o distribución de entrada y de sus requisitos de reglas, alcance y costos.
- **Egreso de la API:** está limitado a PostgreSQL. Si el despliegue requiere servicios externos, descarga de paquetes o APIs de AWS, esas salidas deben diseñarse por destino (por ejemplo, endpoints privados) antes de agregarlas. El NAT de Networking está desactivado por defecto y no se habilita aquí.

## Pruebas de validación

Desde `terraform/environments/dev`, ejecute `terraform test`. Las pruebas usan un proveedor AWS simulado: aceptan un CIDR IPv4 válido y rechazan el rango IPv4 universal, una cadena malformada y una lista vacía. `198.51.100.0/24` aparece únicamente como bloque de documentación reservado dentro de la prueba automatizada; no representa una red autorizada del usuario ni debe copiarse como configuración operativa.

La inspección de reglas confirma únicamente HTTPS por TCP 443 al grupo del balanceador, TCP 8080 entre balanceador y aplicación y TCP 5432 entre aplicación y datos. PostgreSQL no tiene regla de entrada desde CIDR ni salida configurada. No se habilitan SSH ni RDP.

## Límites de la validación

En esta rama, `terraform fmt -recursive`, `terraform init -backend=false`, `terraform validate` y las cuatro pruebas de `terraform test` terminaron correctamente con Terraform 1.16.5 y AWS provider 6.75.0. `terraform plan -refresh=false -input=false -var-file terraform.tfvars.example` no pudo completarse al ejecutarse deliberadamente sin credenciales: el proveedor rechazó el perfil ficticio inexistente `lmsiac-qa-no-profile`. No se usaron credenciales reales, no se ejecutó `terraform apply` y no se crearon recursos. Antes de planificar, copie el archivo de ejemplo a un archivo local ignorado por Git y agregue el CIDR institucional o del laboratorio autorizado. La salida previa del plan solo mostró diferencias de valores de salida; no constituye un plan terminado ni una validación de cambios de infraestructura.
