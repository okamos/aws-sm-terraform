data "aws_iam_policy_document" "read_recovery_secret" {
  statement {
    sid    = "AllowGetSecretValue"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      aws_secretsmanager_secret.recovery.arn
    ]
  }

  statement {
    sid    = "AllowDecryptViaKMS"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]
    resources = [
      aws_kms_key.secrets.arn
    ]
  }
}

resource "aws_iam_policy" "read_recovery_secret" {
  name   = "Read1PasswordRecoverySecret"
  policy = data.aws_iam_policy_document.read_recovery_secret.json
}

data "aws_iam_policy_document" "reader_assume_role" {
  statement {
    sid     = "AllowAssumeRoleWithMFA"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      ]
    }

    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }
  }
}

resource "aws_iam_role" "reader" {
  name               = "SecurityAdminRole"
  description        = "Break-glass role to read recovery code"
  assume_role_policy = data.aws_iam_policy_document.reader_assume_role.json

  max_session_duration = 3600 # 1 hour

  tags = {
    "purpose" = "break-glass"
    "system"  = "security"
  }
}

resource "aws_iam_role_policy_attachment" "attach_reader" {
  role       = aws_iam_role.reader.name
  policy_arn = aws_iam_policy.read_recovery_secret.arn
}
