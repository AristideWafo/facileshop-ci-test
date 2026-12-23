terraform {
  required_version = ">= 1.15"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

locals {
  prefixe = "facileshop-${var.environnement}"

  tags_communs = {
    Projet        = "FacileShop"
    Environnement = var.environnement
  }
}

module "storage" {
  source = "../../modules/storage"

  prefixe     = local.prefixe
  bucket_name = var.bucket_name
  tags        = local.tags_communs
}

module "network" {
  source = "../../modules/network"

  prefixe  = local.prefixe
  vpc_cidr = var.vpc_cidr
  tags     = local.tags_communs
}

module "web" {
  source = "../../modules/web"

  prefixe       = local.prefixe
  environnement = var.environnement
  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.public_subnet_id
  tags          = local.tags_communs
}

locals {
      mal = 1
}
