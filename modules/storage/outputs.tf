output "bucket_name" {
  description = "Nom réel du bucket d'images"
  value       = aws_s3_bucket.images.bucket
}
