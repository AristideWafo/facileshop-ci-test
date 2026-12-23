variable "prefixe" {
  type        = string
  description = "Préfixe des noms, par exemple facileshop-dev"
}

variable "vpc_cidr" {
  type        = string
  description = "Plage d'adresses du VPC"
}

variable "subnets" {
  type        = map(number)
  description = "Un subnet par clé (la clé a est obligatoire) ; la valeur est le numéro de la zone"
  default     = { a = 0, b = 1 }
}

variable "tags" {
  type        = map(string)
  description = "Tags ajoutés à toutes les ressources du module"
  default     = {}
}
