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

# Un seul fournisseur par URL et par compte AWS. Pas d'empreinte : AWS vérifie GitHub avec ses propres autorités.
resource "aws_iam_openid_connect_provider" "github" {
  count = var.fournisseur_existant ? 0 : 1

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.fournisseur_existant ? 1 : 0

  url = "https://token.actions.githubusercontent.com"
}

locals {
  fournisseur_arn = one(concat(aws_iam_openid_connect_provider.github[*].arn, data.aws_iam_openid_connect_provider.github[*].arn))

  # Qui peut prendre quel rôle. Valeurs exactes, jamais de *.
  sujets = {
    plan  = ["${var.prefixe_sub}:pull_request", "${var.prefixe_sub}:ref:refs/heads/main"]
    apply = ["${var.prefixe_sub}:environment:dev"]
  }

  state = "arn:aws:s3:::${var.bucket_state}"
}

data "aws_iam_policy_document" "confiance" {
  for_each = local.sujets

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.fournisseur_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = each.value
    }
  }
}

resource "aws_iam_role" "pipeline" {
  for_each = local.sujets

  name               = "facileshop-gha-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.confiance[each.key].json

  tags = {
    Projet = "FacileShop"
  }
}
