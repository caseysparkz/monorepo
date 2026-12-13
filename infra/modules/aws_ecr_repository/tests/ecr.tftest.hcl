/* ECR Tests */

// Mocks =======================================================================
mock_provider "aws" {
  source = "./tests/mocks/aws"
}

mock_provider "docker" {
  source = "./tests/mocks/docker"
}

mock_provider "null" {
  source = "./tests/mocks/null"
}

// Variables ===================================================================
variables {
  root_domain        = "test.com"
  docker_compose_dir = "./tests/mocks/docker"
  aws_kms_key_arn    = "arn:aws:kms:us-east-1:123456789012:key/mock-key-id"
}

// Tests =======================================================================
run "aws_ecr_repository" {
  command = plan

  assert {
    condition = alltrue([
      for repo in aws_ecr_repository.this :
      repo.image_tag_mutability == "IMMUTABLE"
    ])
    error_message = "Repo immutability mismatch."
  }
}
