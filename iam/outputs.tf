output "role_plan_arn" {
  description = "Rôle en lecture seule (Pull Request et plan sur main)"
  value       = aws_iam_role.pipeline["plan"].arn
}

output "role_apply_arn" {
  description = "Rôle d'écriture sur dev (environnement GitHub dev)"
  value       = aws_iam_role.pipeline["apply"].arn
}
