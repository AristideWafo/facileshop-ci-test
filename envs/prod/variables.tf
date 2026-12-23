variable "environnement" {
  type        = string
  description = "Nom de l'environnement"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environnement)
    error_message = "environnement doit valoir dev, staging ou prod."
  }
}

variable "bucket_name" {
  type        = string
  description = "Nom du bucket d'images, unique au monde"
}

variable "vpc_cidr" {
  type        = string
  description = "Plage d'adresses du VPC"
}
