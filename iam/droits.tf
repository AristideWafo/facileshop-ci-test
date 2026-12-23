# Lecture : ce qu'il faut pour un terraform plan.
data "aws_iam_policy_document" "lecture" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.state]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${local.state}/facileshop/dev/*", "${local.state}/facileshop/prod/*"]
  }

  statement {
    actions   = ["ec2:Describe*"]
    resources = ["*"]
  }

  # Réglages des buckets de dev ; aucun accès aux objets qu'ils contiennent.
  statement {
    actions = [
      "s3:GetAccelerateConfiguration", "s3:GetBucket*", "s3:GetEncryptionConfiguration",
      "s3:GetLifecycleConfiguration", "s3:GetReplicationConfiguration", "s3:ListBucket", "s3:ListTagsForResource",
    ]
    resources = ["arn:aws:s3:::facileshop-dev-*"]
  }
}

# Écriture : seulement dev, ajoutée à la lecture pour le rôle apply.
data "aws_iam_policy_document" "ecriture" {
  statement {
    actions   = ["s3:PutObject"]
    resources = ["${local.state}/facileshop/dev/terraform.tfstate", "${local.state}/facileshop/dev/terraform.tfstate.tflock"]
  }

  statement {
    actions   = ["s3:DeleteObject"]
    resources = ["${local.state}/facileshop/dev/terraform.tfstate.tflock"]
  }

  statement {
    actions   = ["s3:CreateBucket", "s3:DeleteBucket", "s3:PutBucketTagging", "s3:TagResource", "s3:UntagResource"]
    resources = ["arn:aws:s3:::facileshop-dev-*"]
  }

  statement {
    actions = [
      "ec2:CreateInternetGateway", "ec2:CreateRouteTable", "ec2:CreateSecurityGroup", "ec2:CreateSubnet", "ec2:CreateVpc",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["eu-north-1"]
    }
  }

  # Lancer un serveur : dans la région, et seulement de la taille du lab.
  statement {
    actions   = ["ec2:RunInstances"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["eu-north-1"]
    }

    condition {
      test     = "StringEqualsIfExists"
      variable = "ec2:InstanceType"
      values   = ["t3.micro"]
    }
  }

  # Poser des tags : seulement au moment de la création...
  statement {
    actions   = ["ec2:CreateTags"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "ec2:CreateAction"
      values = [
        "CreateInternetGateway", "CreateRouteTable", "CreateSecurityGroup", "CreateSubnet", "CreateVpc", "RunInstances",
      ]
    }
  }

  # ... et modifier ou détruire : seulement ce qui porte le tag Projet = FacileShop.
  statement {
    actions = [
      "ec2:AssociateRouteTable", "ec2:AttachInternetGateway", "ec2:AuthorizeSecurityGroupEgress",
      "ec2:AuthorizeSecurityGroupIngress", "ec2:CreateRoute", "ec2:ModifySubnetAttribute", "ec2:ModifyVpcAttribute",
      "ec2:CreateTags", "ec2:DeleteInternetGateway", "ec2:DeleteRoute", "ec2:DeleteRouteTable",
      "ec2:DeleteSecurityGroup", "ec2:DeleteSubnet", "ec2:DeleteTags", "ec2:DeleteVpc", "ec2:DetachInternetGateway",
      "ec2:DisassociateRouteTable", "ec2:ModifyInstanceAttribute", "ec2:ModifyInstanceMetadataOptions",
      "ec2:RevokeSecurityGroupEgress", "ec2:RevokeSecurityGroupIngress", "ec2:StartInstances", "ec2:StopInstances",
      "ec2:TerminateInstances",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Projet"
      values   = ["FacileShop"]
    }
  }
}

resource "aws_iam_role_policy" "lecture" {
  for_each = aws_iam_role.pipeline

  name   = "lecture"
  role   = each.value.id
  policy = data.aws_iam_policy_document.lecture.json
}

resource "aws_iam_role_policy" "ecriture" {
  name   = "ecriture-dev"
  role   = aws_iam_role.pipeline["apply"].id
  policy = data.aws_iam_policy_document.ecriture.json
}
