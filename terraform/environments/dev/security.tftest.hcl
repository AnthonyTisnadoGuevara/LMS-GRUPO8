mock_provider "aws" {}

run "acepta_cidr_institucional_valido" {
  command = plan

  variables {
    cidr_entrada_https = ["198.51.100.0/24"]
  }
}

run "rechaza_rango_ipv4_universal" {
  command = plan

  variables {
    cidr_entrada_https = ["0.0.0.0/0"]
  }

  expect_failures = [var.cidr_entrada_https]
}

run "rechaza_cidr_ipv4_malformado" {
  command = plan

  variables {
    cidr_entrada_https = ["no-es-un-cidr"]
  }

  expect_failures = [var.cidr_entrada_https]
}

run "rechaza_lista_de_cidr_vacia" {
  command = plan

  variables {
    cidr_entrada_https = []
  }

  expect_failures = [var.cidr_entrada_https]
}
