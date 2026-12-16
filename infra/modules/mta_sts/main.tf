/*
Main

Author:       Casey Sparks
Date:         August 04, 2025
Description:  Create the requisite Cloudflare DNS records.
*/

locals {
  subdomain = "mta-sts.${var.domain}"
  timestamp = time_static.this.unix
  policy = join(
    "\n",
    concat(
      ["version: STSv1", "mode: ${var.policy.mode}"],
      [for host in var.policy.mx : "mx: ${host}"],
      ["max_age: ${var.policy.max_age}"],
    )
  )
  policy_md5  = md5(local.policy)
  policy_path = ".well-known/mta-sts.txt"
}

// Data ========================================================================
data "aws_iam_policy_document" "this" {
  statement { //"PublicReadGetObject"
    sid       = "PublicReadGetObject"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.this.arn}/${local.policy_path}"]

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }
  }
}
// Resources ===================================================================
// AWS -------------------------------------------------------------------------
resource "aws_s3_bucket" "this" { bucket = local.subdomain } // trivy:ignore:AWS-0089

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.this.json
}

resource "aws_s3_bucket_public_access_block" "this" { // trivy:ignore:AWS-0086 trivy:ignore:AWS-0087 trivy:ignore:AWS-0091 trivy:ignore:AWS-0093
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
  skip_destroy            = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" { // trivy:ignore:AWS-0132
  bucket = aws_s3_bucket.this.id

  rule {
    blocked_encryption_types = ["SSE-C"]
    bucket_key_enabled       = true

    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_website_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  index_document { suffix = "index.html" }

  error_document { key = local.policy_path }
}

resource "aws_s3_object" "this" {
  bucket       = aws_s3_bucket.this.id
  key          = local.policy_path
  content      = local.policy
  content_type = "text/plain"
}

// Cloudflare ------------------------------------------------------------------
resource "cloudflare_dns_record" "txt_smtp_tls" {
  zone_id = var.cloudflare_zone_id
  name    = "_smtp._tls.${var.domain}"
  content = "v=TLSRPTv1; rua=mailto:${var.rua};"
  type    = "TXT"
  ttl     = var.ttl
  comment = var.cloudflare_comment
  tags    = var.cloudflare_tags
}

resource "cloudflare_dns_record" "txt_mta_sts" {
  zone_id = var.cloudflare_zone_id
  name    = "_${local.subdomain}"
  content = "v=STSv1; id=${local.timestamp};"
  type    = "TXT"
  ttl     = var.ttl
  comment = var.cloudflare_comment
  tags    = var.cloudflare_tags
}

resource "cloudflare_dns_record" "cname_mta_sts" {
  zone_id = var.cloudflare_zone_id
  name    = local.subdomain
  content = aws_s3_bucket_website_configuration.this.website_endpoint
  type    = "CNAME"
  ttl     = var.ttl
  proxied = true
  comment = var.cloudflare_comment
  tags    = var.cloudflare_tags
}

// Time ------------------------------------------------------------------------
resource "time_static" "this" {
  // Rewrite on change to MTA-STS policy.
  triggers = { policy_md5 = local.policy_md5 }
}
