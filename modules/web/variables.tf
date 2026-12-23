variable "prefixe" {
  type        = string
  description = "Préfixe des noms, par exemple facileshop-dev"
}

variable "environnement" {
  type        = string
  description = "Nom affiché sur la page"
}

variable "vpc_id" {
  type        = string
  description = "VPC du security group"
}

variable "subnet_id" {
  type        = string
  description = "Subnet public du serveur"
}

variable "ami_filtre" {
  type        = string
  description = "Motif du nom de l'AMI Ubuntu à utiliser"
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"
}

variable "instance_type" {
  type        = string
  description = "Taille du serveur"
  default     = "t3.micro"
}

variable "tags" {
  type        = map(string)
  description = "Tags ajoutés à toutes les ressources du module"
  default     = {}
}
