variable "primary_region" {
  type    = string
  default = "ap-northeast-1"
}

variable "replica_region" {
  type    = string
  default = "us-east-1"
}

variable "enable_replication" {
  type    = bool
  default = false
}

variable "key_alias" {
  type    = string
  default = "alias/secrets/something"
}

variable "secret_name" {
  type    = string
  default = "security/recovery"
}

variable "reader_role_name" {
  type    = string
  default = "SecurityAdminRole"
}
