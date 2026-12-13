/* Terraform and Providers */

// Terraform ===================================================================
terraform {
  required_version = ">= 1.10.5, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.74.0, < 7.0.0"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 4.7.0, < 5.0.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.3.2, < 4.0.0"
    }
  }
}

// Providers ===================================================================
provider "docker" {
  host = var.docker_socket

  registry_auth {
    address  = data.aws_ecr_authorization_token.this.proxy_endpoint
    username = data.aws_ecr_authorization_token.this.user_name
    password = data.aws_ecr_authorization_token.this.password
  }
}
