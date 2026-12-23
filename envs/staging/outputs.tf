output "images_bucket" {
  description = "Nom réel du bucket d'images"
  value       = module.storage.bucket_name
}

output "web_public_ip" {
  description = "Adresse IP publique du serveur web"
  value       = module.web.public_ip
}
