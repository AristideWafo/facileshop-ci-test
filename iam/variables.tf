variable "prefixe_sub" {
  type        = string
  description = "Début du claim sub du dépôt, donné par gh api repos/{owner}/{repo}/actions/oidc/customization/sub -q .sub_claim_prefix"

  validation {
    condition     = can(regex("^repo:[^/*]+/[^/*:]+$", var.prefixe_sub))
    error_message = "Attendu : repo:PROPRIETAIRE/DEPOT ou repo:PROPRIETAIRE@ID/DEPOT@ID, sans * ni suffixe."
  }
}

variable "bucket_state" {
  type        = string
  description = "Nom du bucket de state (celui des backend.tf)"
}

variable "fournisseur_existant" {
  type        = bool
  description = "true si le compte a déjà le fournisseur OIDC de GitHub : il est lu, jamais modifié ni détruit"
}
