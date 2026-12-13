###############################################################################
# S3 Artifacts Tests
#

## Mocks ======================================================================
mock_provider "aws" {
  source = "./tests/mocks/aws"
}

## Variables ==================================================================
variables {
  root_domain = "test.com"
  kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/mock-key-id"
}

## Tests ======================================================================
run "aws_s3_bucket_artifacts" {
  command = plan

  assert {
    condition     = aws_s3_bucket.this.bucket == "test.com-artifacts"
    error_message = "Invalid bucket name."
  }

  assert {
    condition     = aws_s3_bucket.this.force_destroy == false
    error_message = "Artifacts bucket should not force destroy."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls == true
    error_message = "Artifacts bucket should block public ACLs."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_policy == true
    error_message = "Artifacts bucket should block public policy."
  }

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Artifacts bucket versioning should be enabled."
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"
    error_message = "Artifacts bucket should use KMS encryption."
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default[0].kms_master_key_id == var.kms_key_arn
    error_message = "Invalid KMS key ARN."
  }
}
