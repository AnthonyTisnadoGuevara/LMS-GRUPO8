# Base de datos Aurora PostgreSQL

El módulo define un clúster Aurora PostgreSQL privado con un DB Subnet Group, una instancia Writer y una instancia Reader/Failover en dos Availability Zones. Reutiliza las subredes privadas de datos y el Security Group definido por el módulo `security`; no abre acceso por CIDR ni asigna direcciones públicas.

El cifrado en reposo está habilitado. Al no fijar un ARN de clave, RDS utiliza la clave administrada por AWS para el servicio. RDS administra la contraseña del usuario maestro en Secrets Manager. El ARN se expone como output sensible; el valor de la contraseña no se expone ni se consume en ECS.

La retención de backups, las ventanas UTC, la versión del motor, las clases de Writer y Reader, el nombre de base de datos, el usuario maestro, el comportamiento de actualizaciones y la prioridad de promoción de la réplica son entradas obligatorias. No se incluyen valores operativos de ejemplo.

`endpoint_writer` es el endpoint de clúster para operaciones de lectura/escritura y failover. `endpoint_reader` queda disponible para una futura estrategia explícita de lecturas; el backend actual no se conecta al Reader. El módulo no crea usuarios runtime o de migración ni ejecuta Flyway.

## Dependencias

El entorno suministra el ID de VPC, las dos subredes privadas de datos, sus zonas de disponibilidad y el Security Group de datos. Ese grupo debe permitir TCP PostgreSQL solamente desde el Security Group de ECS. Las subredes de datos existentes tienen rutas privadas sin salida a Internet; el tráfico de Aurora y ECS utiliza el enrutamiento local de la VPC.
