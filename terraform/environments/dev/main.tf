provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "../../modules/networking"
}
