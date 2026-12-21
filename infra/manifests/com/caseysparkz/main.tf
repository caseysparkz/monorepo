/* Main */

locals {
  aws_account_id = data.aws_caller_identity.this.account_id
  environment    = "prod"
  project        = "caseysparkz"
  application    = "root"
  namespace      = "${local.environment}-${local.project}-${local.application}"
  owner          = "security@${var.root_domain}"
  caa_records = {
    issue_pki_goog = {
      flags = 0
      tag   = "issue"
      value = "pki.goog"
    }
    issue_letsencrypt_org = {
      flags = 0
      tag   = "issue"
      value = "letsencrypt.org"
    }
    iodef_security = {
      flags = 0
      tag   = "iodef"
      value = "mailto:security@${var.root_domain}"
    }
  }
  common_tags = {
    Application = local.application
    Domain      = var.root_domain
    Environment = local.environment
    ManagedBy   = "terraform"
    Namespace   = local.namespace
    Project     = local.project
    Repo        = "github.com/caseysparkz/monorepo"
    RepoPath    = "infra/manifests/com/caseysparkz"
    Owner       = local.owner
  }
  dmarc_list = [ // Parsed to string
    { key = "p", value = "reject" },
    { key = "sp", value = "reject" },
    { key = "adkim", value = "s" },
    { key = "aspf", value = "s" },
    { key = "fo", value = 1 },
    { key = "pct", value = 100 },
    { key = "rua", value = "mailto:dmarc_rua@${var.root_domain}" },
    { key = "ruf", value = "mailto:dmarc_ruf@${var.root_domain}" },
  ]
  dmarc_policy       = join(";", [for item in local.dmarc_list : "${item.key}=${item.value}"]) // Parse local.dmarc_list
  cloudflare_comment = "Terraform managed."
  cloudflare_zone_id = data.cloudflare_zone.this.zone_id
  cloudflare_zone_settings = {
    always_use_https         = "on"
    automatic_https_rewrites = "on"
    http3                    = "on"
    min_tls_version          = "1.2"
    opportunistic_encryption = "on"
    ssl                      = "flexible"
    tls_1_3                  = "on"
  }
}

// Data =========================================================================
data "cloudflare_zone" "this" { filter = { name = var.root_domain } }

data "aws_caller_identity" "this" {}

data "aws_iam_policy_document" "aws_kms_key" {
  statement {
    sid       = "AllowCloudwatchUseKey"
    effect    = "Allow"
    resources = [aws_kms_key.this.arn]
    actions = [
      "kms:Encrypt*",
      "kms:Decrypt*",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:Describe*",
    ]

    principals {
      type        = "Service"
      identifiers = ["logs.amazonaws.com"]
    }

    condition {
      test     = "ArnLike"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = ["arn:aws:logs:*:${local.aws_account_id}:*"]
    }
  }

  statement {
    sid    = "AllowBedrockToUseKMSKey"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:Reencrypt",
    ]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.aws_account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:bedrock:${var.aws_region}:${local.aws_account_id}:*"]
    }
  }

  statement {
    sid       = "EnableIAMUserPermissions"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = [aws_kms_key.this.arn]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.aws_account_id}:root"]
    }
  }
}

// Resources ===================================================================
// KMS -------------------------------------------------------------------------
resource "aws_kms_key" "this" {
  description             = "KMS key to encrypt domain artifacts/S3 bucket objects."
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = { Name = "${local.namespace}-kms-key" }
}

resource "aws_kms_alias" "this" {
  name          = "alias/${local.namespace}-kms-key"
  target_key_id = aws_kms_key.this.id
}

resource "aws_kms_key_policy" "this" {
  key_id                             = aws_kms_key.this.id
  bypass_policy_lockout_safety_check = false
  policy                             = data.aws_iam_policy_document.aws_kms_key.json
}

// Cloudflare ------------------------------------------------------------------
resource "cloudflare_zone_setting" "root_zone" {
  for_each   = local.cloudflare_zone_settings
  zone_id    = local.cloudflare_zone_id
  setting_id = each.key
  value      = each.value
}

resource "cloudflare_dns_record" "txt" {
  for_each = var.txt_records
  zone_id  = local.cloudflare_zone_id
  name     = "${each.value}.${var.root_domain}"
  content  = each.key
  type     = "TXT"
  ttl      = 1
  proxied  = false
  comment  = local.cloudflare_comment
}

resource "cloudflare_dns_record" "pka" {
  for_each = var.pka_records
  zone_id  = local.cloudflare_zone_id
  name     = "${each.key}._pka.${var.root_domain}"
  content  = "v=pka1; fpr=${each.value}"
  type     = "TXT"
  ttl      = 1
  proxied  = false
  comment  = local.cloudflare_comment
}

resource "cloudflare_dns_record" "caa" {
  for_each = local.caa_records
  zone_id  = local.cloudflare_zone_id
  name     = var.root_domain
  type     = "CAA"
  ttl      = 1
  comment  = local.cloudflare_comment
  data = {
    flags = each.value.flags
    tag   = each.value.tag
    value = each.value.value
  }
}

// Modules =====================================================================
// ResourceGroups --------------------------------------------------------------
module "aws_resourcegroups_group" {
  source              = "../../../modules/aws_resourcegroup_by_tagset"
  resource_group_name = "${local.namespace}-rg"
  common_tags         = { Namespace = local.namespace }
}

// Proton: @ -------------------------------------------------------------------
module "proton" {
  source             = "../../../modules/proton_domain"
  cloudflare_zone_id = local.cloudflare_zone_id
  cloudflare_comment = local.cloudflare_comment
  domain             = var.root_domain
  txt_verification   = "protonmail-verification=af8861ffc1961e58bfc47af155f91c468923c49d"
  dmarc_policy       = local.dmarc_policy
  dkim_record = {
    "protonmail._domainkey"  = "protonmail.domainkey.d56wvdqzbgjl657p6p37duzymskqqisyreca5lrft72j35tshomoq.domains.proton.ch"
    "protonmail2._domainkey" = "protonmail2.domainkey.d56wvdqzbgjl657p6p37duzymskqqisyreca5lrft72j35tshomoq.domains.proton.ch"
    "protonmail3._domainkey" = "protonmail3.domainkey.d56wvdqzbgjl657p6p37duzymskqqisyreca5lrft72j35tshomoq.domains.proton.ch"
  }
}

// Proton: home. ---------------------------------------------------------------
module "proton_home" {
  source             = "../../../modules/proton_domain"
  cloudflare_zone_id = local.cloudflare_zone_id
  cloudflare_comment = local.cloudflare_comment
  domain             = "home.${var.root_domain}"
  txt_verification   = "protonmail-verification=9b021e210af76144b6841abcc22762b764d6636b"
  mx_record          = {}
  spf_record         = "v=spf1 include:_spf.protonmail.ch -all"
  dmarc_policy       = local.dmarc_policy
  dkim_record = {
    "protonmail._domainkey"  = "protonmail.domainkey.d4gc64isfcsi5uij7rmm2nggww7zvww7zvmtyw5guqxefeghia2wq.domains.proton.ch"
    "protonmail2._domainkey" = "protonmail2.domainkey.d4gc64isfcsi5uij7rmm2nggww7zvww7zvmtyw5guqxefeghia2wq.domains.proton.ch"
    "protonmail3._domainkey" = "protonmail3.domainkey.d4gc64isfcsi5uij7rmm2nggww7zvww7zvmtyw5guqxefeghia2wq.domains.proton.ch"
  }
}

// Proton: mta-sts -------------------------------------------------------------
module "mta_sts" { // trivy:ignore:AWS-0320
  source             = "../../../modules/mta_sts"
  cloudflare_zone_id = local.cloudflare_zone_id
  cloudflare_comment = local.cloudflare_comment
  domain             = var.root_domain
  rua                = "security+tlsrpt@${var.root_domain}"
  policy = {
    mode    = "testing"
    mx      = keys(var.mx_servers)
    max_age = 86400 // TODO
  }
}

// Outputs =====================================================================
output "root_domain" {
  description = "Root domain of the deployed infrastructure"
  value       = var.root_domain
  sensitive   = false
}

output "aws_kms_key_id" {
  description = "ID of the KMS key used to encrypt all domain artifacts."
  value       = aws_kms_key.this.key_id
  sensitive   = false
}

output "aws_kms_key_arn" {
  description = "ARN of the KMS key used to encrypt all domain artifacts."
  value       = aws_kms_key.this.arn
  sensitive   = false
}

output "cloudflare_zone_id" {
  description = "ID of the Cloudflare root zone."
  value       = local.cloudflare_zone_id
  sensitive   = false
}

output "caa_records" {
  description = "CAA records for the apex zone."
  sensitive   = false
  value       = local.caa_records
}
