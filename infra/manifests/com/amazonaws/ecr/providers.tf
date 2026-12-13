/* Terraform and Providers */

// Terraform ===================================================================
terraform {
  required_version = ">= 1.16.6, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "3.3.2"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }

  backend "s3" {
    bucket       = "com.caseysparkz.tfstate"
    key          = "com/amazonaws/ecr.tfstate"
    region       = "us-west-2"
    use_lockfile = true
  }
}

// Providers ===================================================================
provider "aws" {
  region = "us-west-2"

  default_tags { tags = local.common_tags }
}
