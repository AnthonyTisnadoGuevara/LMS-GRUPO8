mock_provider "aws" {}

run "crea_nat_y_rutas_en_cada_zona" {
  command = apply

  variables {
    cidr_entrada_https = ["198.51.100.0/24"]
  }

  assert {
    condition     = toset(keys(output.nat_por_zona)) == toset(var.zonas_disponibilidad)
    error_message = "Debe existir un NAT Gateway asociado a cada zona de disponibilidad."
  }

  assert {
    condition = alltrue([
      for zona, nat in output.nat_por_zona :
      nat.id_nat_gateway == nat.id_nat_gateway_en_ruta &&
      nat.id_elastic_ip == nat.id_elastic_ip_asignada &&
      nat.id_subred_publica == nat.id_subred_nat &&
      nat.id_subred_aplicaciones == nat.id_subred_asociada &&
      nat.id_tabla_rutas == nat.id_tabla_rutas_asociada &&
      nat.destino_ruta_ipv4 == "0.0.0.0/0"
    ])
    error_message = "Cada subred privada de aplicaciones debe usar la tabla y el NAT de su zona, con una Elastic IP asignada."
  }
}
