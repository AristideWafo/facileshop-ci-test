terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

resource "aws_s3_bucket" "images" {
  bucket = var.bucket_name

  tags = merge(var.tags, { Name = "${var.prefixe}-images" })
}
