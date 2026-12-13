/* Terraform and Providers */

terraform {
  required_version = ">= 1.10.5, < 2.0.0"

  required_providers {
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.8.1, < 3.0.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.74.0, < 7.0.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.30.0, < 6.0.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.9.1, < 3.0.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.3.2, < 4.0.0"
    }
  }
}
