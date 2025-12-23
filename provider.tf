provider "aws" {
  region = var.primary_region
}

# need if multi region replication
provider "aws" {
  alias  = "replica"
  region = var.replica_region
}
