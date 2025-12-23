data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "kms_key_policy" {
  statement {
    sid    = "AllowRootAdmin"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowSecretsManagerUseKey"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["secretsmanager.amazonaws.com"]
    }
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey",
      "kms:DescribeKey"
    ]
    resources = ["*"]
  }
}

resource "aws_kms_key" "secrets" {
  description             = "CMK for Secrets Manager: 1Password recovery code"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_key_policy.json

  # turn true multi_region if replication is needed
  multi_region = var.enable_replication
}

resource "aws_kms_alias" "secrets" {
  name          = var.key_alias
  target_key_id = aws_kms_key.secrets.key_id
}

resource "aws_kms_replica_key" "secrets" {
  count           = var.enable_replication ? 1 : 0
  provider        = aws.replica
  description     = "Replica CMK for Secrets Manager: 1Password recovery code"
  primary_key_arn = aws_kms_key.secrets.arn

  deletion_window_in_days = 30
}

resource "aws_kms_alias" "secrets_replica" {
  count         = var.enable_replication ? 1 : 0
  provider      = aws.replica
  name          = var.key_alias
  target_key_id = aws_kms_replica_key.secrets[0].key_id
}
