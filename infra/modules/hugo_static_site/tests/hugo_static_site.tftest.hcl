/* Hugo Static Site Tests */

// Mocks =======================================================================
mock_provider "archive" { source = "./tests/mocks/archive" }

mock_provider "aws" { source = "./tests/mocks/aws" }

mock_provider "cloudflare" { source = "./tests/mocks/cloudflare" }

mock_provider "local" { source = "./tests/mocks/local" }

mock_provider "null" { source = "./tests/mocks/null" }

// Variables ===================================================================
variables {
  artifact_bucket_id            = "mock-artifact-bucket"
  js_contact_form_template_path = "./tests/mocks/contact_form.js.tftpl"
  aws_kms_key_arn               = "arn:aws:kms:us-east-1:123456789012:key/mock-key-id"
  root_domain                   = "test.com"
  subdomain                     = "www.test.com"
  site_title                    = "Test Site"
  hugo_dir                      = "./tests/mocks/hugo"
}

// Tests =======================================================================
run "hugo_static_site" {
  command = plan

  assert {
    condition     = aws_s3_bucket.www_site.bucket == "www.test.com"
    error_message = "WWW bucket name should match subdomain."
  }

  assert {
    condition     = aws_s3_bucket.web_root.bucket == "test.com"
    error_message = "Root bucket name should match root domain."
  }

  assert {
    condition     = aws_s3_bucket_versioning.www_site.versioning_configuration[0].status == "Enabled"
    error_message = "WWW bucket versioning should be enabled."
  }

  assert {
    condition     = one(aws_s3_bucket_server_side_encryption_configuration.www_site.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "AES256"
    error_message = "WWW bucket encryption should be AES256."
  }

  assert {
    condition     = aws_s3_bucket_website_configuration.www_site.index_document[0].suffix == "index.html"
    error_message = "Index document should be index.html."
  }

  assert {
    condition     = aws_s3_bucket_website_configuration.www_site.error_document[0].key == "404.html"
    error_message = "Error document should be 404.html."
  }

  assert {
    condition     = aws_s3_bucket_website_configuration.web_root.redirect_all_requests_to[0].protocol == "https"
    error_message = "Root bucket should redirect via HTTPS."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.web_root.block_public_acls == true
    error_message = "Root bucket should block public ACLs."
  }

  assert {
    condition     = aws_lambda_function.contact_form.runtime == "python3.14"
    error_message = "Lambda runtime should be python3.14."
  }

  assert {
    condition     = aws_lambda_function.contact_form.handler == "lambda_contact_form.lambda_handler"
    error_message = "Invalid Lambda handler."
  }

  assert {
    condition     = aws_cloudwatch_log_group.lambda_contact_form.retention_in_days == 14
    error_message = "Log retention should be 14 days."
  }
}
