terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = [var.ami_filtre]
  }
}

resource "aws_security_group" "web" {
  name   = "${var.prefixe}-web"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Gardé après le drift du stage 5 : ouvert à la main, décision validée par l'équipe.
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.prefixe}-web" })
}

# Renommage sans destruction : l'ancienne adresse est déplacée dans le state.
moved {
  from = aws_instance.web
  to   = aws_instance.serveur
}

resource "aws_instance" "serveur" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  user_data = <<-EOT
    #!/bin/bash
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y nginx
    echo "<h1>FacileShop - ${var.environnement}</h1>" > /var/www/html/index.html
    systemctl enable --now nginx
  EOT

  user_data_replace_on_change = true

  # IMDSv2 obligatoire : un script du serveur ne peut pas voler ses identifiants par une simple requête.
  metadata_options {
    http_tokens = "required"
  }

  # Disque chiffré (gratuit).
  root_block_device {
    encrypted = true
  }

  # Une nouvelle AMI publiée ne doit pas remplacer le serveur en place.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = merge(var.tags, { Name = "${var.prefixe}-web" })
}
