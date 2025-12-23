terraform {
  backend "s3" {
    bucket         = "okamos"
    key            = "security/recovery/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
