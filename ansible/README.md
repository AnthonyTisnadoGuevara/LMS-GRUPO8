# Ansible en LMSIAC

## Alcance de configuración

La arquitectura revisada en `feature/terraform-compute` ejecuta la API en Amazon ECS con AWS Fargate. No define instancias EC2, máquinas virtuales ni otros hosts administrables. Fargate administra los hosts subyacentes y no ofrece acceso SSH para que Ansible configure el sistema operativo de las tareas.

Por este motivo, esta etapa no incorpora inventarios de hosts, roles, variables de conexión, credenciales, templates ni playbooks de configuración. Tampoco se usa Ansible para modificar definiciones de tarea, redes, grupos de seguridad o servicios ECS, que ya son responsabilidad de Terraform y ECS.

## Decisión de la etapa

La implementación revisada usa `launch_type = "FARGATE"`, despliega las tareas en subredes privadas y asigna `assign_public_ip = false`. No existe un grupo de hosts al que aplicar configuración de sistema operativo.

La configuración de Ansible queda intencionalmente sin playbooks ni inventarios. Crear un inventario con direcciones de ejemplo o declarar servidores que Terraform no administra induciría a ejecutar automatizaciones contra objetivos inexistentes. Esta etapa solo deberá ampliarse si la arquitectura incorpora hosts administrables o se define una tarea concreta compatible con Ansible que no duplique las responsabilidades de Terraform y ECS.
