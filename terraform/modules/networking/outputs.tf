output "id_vpc" {
  description = "Identificador de la VPC creada para el entorno."
  value       = aws_vpc.principal.id
}

output "cidr_vpc" {
  description = "Bloque CIDR IPv4 de la VPC creada."
  value       = aws_vpc.principal.cidr_block
}

output "nombre_vpc" {
  description = "Nombre asignado a la VPC mediante la etiqueta Name."
  value       = aws_vpc.principal.tags["Name"]
}

output "id_internet_gateway" {
  description = "Identificador del Internet Gateway asociado a la VPC."
  value       = aws_internet_gateway.principal.id
}

output "ids_subredes_publicas" {
  description = "Identificadores de las dos subredes públicas, en el orden de las zonas de disponibilidad."
  value       = aws_subnet.publica[*].id
}

output "cidr_subredes_publicas" {
  description = "Bloques CIDR de las subredes públicas."
  value       = aws_subnet.publica[*].cidr_block
}

output "ids_subredes_privadas_aplicaciones" {
  description = "Identificadores de las dos subredes privadas de aplicaciones."
  value       = aws_subnet.privada_aplicaciones[*].id
}

output "cidr_subredes_privadas_aplicaciones" {
  description = "Bloques CIDR de las subredes privadas de aplicaciones."
  value       = aws_subnet.privada_aplicaciones[*].cidr_block
}

output "ids_subredes_privadas_datos" {
  description = "Identificadores de las dos subredes privadas de datos."
  value       = aws_subnet.privada_datos[*].id
}

output "cidr_subredes_privadas_datos" {
  description = "Bloques CIDR de las subredes privadas de datos."
  value       = aws_subnet.privada_datos[*].cidr_block
}

output "id_tabla_rutas_publicas" {
  description = "Identificador de la tabla de rutas públicas."
  value       = aws_route_table.publica.id
}

output "id_tabla_rutas_privadas_aplicaciones" {
  description = "Identificador de la tabla de rutas privadas de aplicaciones."
  value       = aws_route_table.privada_aplicaciones.id
}

output "id_tabla_rutas_privadas_datos" {
  description = "Identificador de la tabla de rutas privadas de datos."
  value       = aws_route_table.privada_datos.id
}

output "nat_gateway_habilitado" {
  description = "Indica si el entorno crea un NAT Gateway para las subredes de aplicaciones."
  value       = var.nat_gateway_habilitado
}

output "id_nat_gateway" {
  description = "Identificador del NAT Gateway; null cuando el recurso no se crea."
  value       = var.nat_gateway_habilitado ? aws_nat_gateway.principal[0].id : null
}
