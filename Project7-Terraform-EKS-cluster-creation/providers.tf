provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "demo"
      Project     = "application-eks"
      ManagedBy   = "Terraform"
    }
  }
}