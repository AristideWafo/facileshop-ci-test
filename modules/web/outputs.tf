output "public_ip" {
  description = "Adresse IP publique du serveur web"
  value       = aws_instance.serveur.public_ip
}
