output "bucket_name" {
  description = "Nome do bucket de histórico de infraestrutura"
  value       = aws_s3_bucket.infrastructure_history.id
}

output "bucket_arn" {
  description = "ARN do bucket de histórico de infraestrutura"
  value       = aws_s3_bucket.infrastructure_history.arn
}

output "bucket_region" {
  description = "Região configurada para o bucket"
  value       = var.aws_region
}
