terraform {
  required_version = "~> 1.11"

  required_providers {
    aws = {
      version = "~>6.0"
      source  = "hashicorp/aws"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.7"
    }
  }
}
