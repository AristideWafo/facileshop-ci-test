output "vpc_id" {
  description = "Identifiant du VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "Identifiant du subnet public a, avec sa route vers Internet"
  value       = aws_subnet.public["a"].id

  # Qui utilise ce subnet attend aussi la route (le serveur installe nginx au démarrage).
  depends_on = [aws_route_table_association.public]
}
