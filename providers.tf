# providers.tf

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # terraform {
  #   backend "s3" {
  #     bucket         = "multi-tier-bucket-2026"
  #     key            = "path/to/state"
  #     region         = "us-east-1"
  #     dynamodb_table = "state_locks"
  #   }
  # }

}

provider "aws" {
  region = "us-east-1"
}