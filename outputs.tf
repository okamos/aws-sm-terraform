output "secret_arn" {
  value = aws_secretsmanager_secret.recovery.arn
}

output "kms_key_arn" {
  value = aws_kms_key.secrets.arn
}
