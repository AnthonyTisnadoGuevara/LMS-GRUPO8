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

output "ids_tablas_rutas_privadas_aplicaciones" {
  description = "Identificadores de las tablas de rutas privadas de aplicaciones, en el orden de las zonas de disponibilidad."
  value       = aws_route_table.privada_aplicaciones[*].id
}

output "id_tabla_rutas_privadas_datos" {
  description = "Identificador de la tabla de rutas privadas de datos."
  value       = aws_route_table.privada_datos.id
}

output "nat_por_zona" {
  description = "Identificadores y rutas de los NAT Gateway y sus Elastic IP, asociados por zona de disponibilidad."
  value = {
    for indice, zona in var.zonas_disponibilidad : zona => {
      id_nat_gateway          = aws_nat_gateway.aplicaciones[indice].id
      id_nat_gateway_en_ruta  = aws_route.privada_aplicaciones_nat[indice].nat_gateway_id
      id_elastic_ip           = aws_eip.nat[indice].id
      id_elastic_ip_asignada  = aws_nat_gateway.aplicaciones[indice].allocation_id
      ip_publica              = aws_eip.nat[indice].public_ip
      id_subred_publica       = aws_subnet.publica[indice].id
      id_subred_nat           = aws_nat_gateway.aplicaciones[indice].subnet_id
      id_subred_aplicaciones  = aws_subnet.privada_aplicaciones[indice].id
      id_subred_asociada      = aws_route_table_association.privada_aplicaciones[indice].subnet_id
      id_tabla_rutas          = aws_route_table.privada_aplicaciones[indice].id
      id_tabla_rutas_asociada = aws_route_table_association.privada_aplicaciones[indice].route_table_id
      destino_ruta_ipv4       = aws_route.privada_aplicaciones_nat[indice].destination_cidr_block
    }
  }
}
