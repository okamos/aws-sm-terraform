resource "aws_secretsmanager_secret" "recovery" {
  name                    = var.secret_name
  description             = "Recovery code (break-glass). DO NOT store some services' credentials here."
  kms_key_id              = aws_kms_key.secrets.arn
  recovery_window_in_days = 30

  dynamic "replica" {
    for_each = var.enable_replication ? [1] : []
    content {
      region     = var.replica_region
      kms_key_id = aws_kms_replica_key.secrets[0].arn
    }
  }

  tags = {
    "system"  = "security"
    "purpose" = "break-glass"
  }
}
