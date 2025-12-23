# AWS Secrets Manager with Terraform

This Terraform configuration sets up AWS Secrets Manager with KMS encryption and optional cross-region replication for secure secret storage.

## Features

- **Secure Secret Storage**: AWS Secrets Manager with KMS encryption
- **Cross-Region Replication**: Optional secret replication to a secondary region
- **IAM Role Management**: Dedicated role for secret access with least privilege
- **Remote State Management**: S3 backend with DynamoDB locking

## Architecture

- **Primary Region**: ap-northeast-1 (configurable)
- **Replica Region**: us-east-1 (configurable)
- **KMS Encryption**: Dedicated KMS keys for secret encryption
- **Access Control**: IAM role with read-only permissions

## Quick Start

### 1. Bootstrap Remote State (First Time Only)

```bash
cd bootstrap
terraform init
terraform plan -var="state_bucket_name=your-unique-bucket-name"
terraform apply -var="state_bucket_name=your-unique-bucket-name"
```

### 2. Deploy Secrets Manager

```bash
terraform init
terraform plan
terraform apply
```

## Configuration

### Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `primary_region` | Primary AWS region | `ap-northeast-1` |
| `replica_region` | Replica AWS region | `us-east-1` |
| `enable_replication` | Enable cross-region replication | `false` |
| `key_alias` | KMS key alias | `alias/secrets/something` |
| `secret_name` | Secret name in Secrets Manager | `security/recovery` |
| `reader_role_name` | IAM role name for secret access | `SecurityAdminRole` |

### Example Configuration

```hcl
# terraform.tfvars
primary_region = "ap-northeast-1"
replica_region = "us-west-2"
enable_replication = true
secret_name = "myapp/recovery"
```

## Usage

### Access the Secret

```bash
# Assume the reader role
aws sts assume-role --role-arn arn:aws:iam::ACCOUNT:role/SecurityAdminRole --role-session-name recovery-access

# Retrieve secret value
aws secretsmanager get-secret-value --secret-id security/recovery
```

### Update Secret Value

```bash
aws secretsmanager update-secret --secret-id security/recovery --secret-string "new-secret-value"
```

## Security Considerations

- Secrets are encrypted with dedicated KMS keys
- IAM role follows least privilege principle
- Recovery window set to 30 days for accidental deletion protection
- Cross-region replication available for disaster recovery

## File Structure

```
├── bootstrap/          # Remote state setup
│   └── main.tf        # S3 bucket and DynamoDB table
├── iam.tf             # IAM roles and policies
├── kms.tf             # KMS key configuration
├── secrets.tf         # Secrets Manager configuration
├── variables.tf       # Input variables
├── outputs.tf         # Output values
├── provider.tf        # AWS provider configuration
└── backend.tf         # Terraform backend configuration
```

## Outputs

- `secret_arn`: ARN of the created secret
- `kms_key_arn`: ARN of the KMS key
- `reader_role_arn`: ARN of the IAM reader role

## Requirements

- Terraform >= 1.0
- AWS CLI configured
- Appropriate AWS permissions for resource creation
