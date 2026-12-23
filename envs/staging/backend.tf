terraform {
  backend "s3" {
    bucket       = "facileshop-tfstate-jt41657"
    key          = "facileshop/staging/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
