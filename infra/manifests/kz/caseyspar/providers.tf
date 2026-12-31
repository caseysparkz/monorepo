/* Terraform and Providers */

locals { aws_account_id = data.aws_caller_identity.current.account_id }

// Terraform ===================================================================
terraform {
  required_version = ">= 1.16.6, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }

  backend "s3" {
    bucket       = "com.caseysparkz.tfstate"
    key          = "kz/caseyspar.tfstate"
    region       = "us-west-2"
    use_lockfile = true
  }
}

// Providers ===================================================================
provider "aws" { region = var.aws_region }

provider "cloudflare" { api_token = ephemeral.aws_secretsmanager_secret_version.cloudflare_token.secret_string }

// Data ========================================================================
data "aws_caller_identity" "current" {}

data "aws_secretsmanager_secret" "cloudflare_token" {
  arn = "arn:aws:secretsmanager:${var.aws_region}:${local.aws_account_id}:secret:cloudflare/api_token"
}

ephemeral "aws_secretsmanager_secret_version" "cloudflare_token" {
  secret_id = data.aws_secretsmanager_secret.cloudflare_token.id
}
