/* Terraform and Providers */

locals { aws_account_id = data.aws_caller_identity.this.account_id }

// Terraform ===================================================================
terraform {
  required_version = ">= 1.16.6, < 2.0.0"

  required_providers {
    // Manifest deps
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    // Module deps
    archive = {
      source  = "hashicorp/archive"
      version = "2.8.1"
    }
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
    null = {
      source  = "hashicorp/null"
      version = "3.3.2"
    }
  }

  backend "s3" {
    bucket       = "com.caseysparkz.tfstate"
    key          = "com/caseysparkz/www.tfstate"
    region       = "us-west-2"
    use_lockfile = true
  }
}

// Providers ===================================================================
provider "aws" {
  region = var.aws_region

  default_tags { tags = local.common_tags }
}

provider "cloudflare" { api_token = ephemeral.aws_secretsmanager_secret_version.cloudflare_token.secret_string }

// Data ========================================================================
data "aws_caller_identity" "this" {}

data "aws_secretsmanager_secret" "cloudflare_token" { name = "cloudflare/api_token" }

ephemeral "aws_secretsmanager_secret_version" "cloudflare_token" {
  secret_id = data.aws_secretsmanager_secret.cloudflare_token.id
}
