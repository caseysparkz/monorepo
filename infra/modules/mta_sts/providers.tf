/* Terraform and Providers */

// Terraform ===================================================================
terraform {
  required_version = ">= 1.10.5, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.74.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.30.0, < 6.0.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.14.2, < 1.0.0"
    }
  }
}
