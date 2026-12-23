variable "prefixe" {
  type        = string
  description = "Préfixe des noms, par exemple facileshop-dev"
}

variable "bucket_name" {
  type        = string
  description = "Nom du bucket d'images, unique au monde"
}

variable "tags" {
  type        = map(string)
  description = "Tags ajoutés à toutes les ressources du module"
  default     = {}
}
