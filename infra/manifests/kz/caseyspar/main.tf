/* Main */

locals {
  caa_records = {
    iodef = {
      flags = 0
      tag   = "iodef"
      value = "security+caa@${var.root_domain}"
    }
    self = { // No web-presence for domain, so only allow self-signed
      flags = 0
      tag   = "issue"
      value = var.root_domain
    }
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
  cloudflare_txt_records = { "did=did:plc:wjrfbvk2xnimzzqrotghreq7" = "_atproto" }
}

// Data ========================================================================
data "cloudflare_zone" "this" { filter = { name = var.root_domain } }

// Modules =====================================================================
module "proton" {
  source             = "../../../modules/proton_domain"
  cloudflare_zone_id = local.cloudflare_zone_id
  cloudflare_comment = local.cloudflare_comment
  domain             = var.root_domain
  txt_verification   = "protonmail-verification=bc5816f2765b404f9a7ca06d635c2ead61fdfe82"
  dmarc_policy       = local.dmarc_policy
  dkim_record = {
    "protonmail._domainkey"  = "protonmail.domainkey.dvjouhoyu2azb2o522cqwbynlvqcp3b4lwqrmv5curwfg7bcit5ka.domains.proton.ch"
    "protonmail2._domainkey" = "protonmail2.domainkey.dvjouhoyu2azb2o522cqwbynlvqcp3b4lwqrmv5curwfg7bcit5ka.domains.proton.ch"
    "protonmail3._domainkey" = "protonmail3.domainkey.dvjouhoyu2azb2o522cqwbynlvqcp3b4lwqrmv5curwfg7bcit5ka.domains.proton.ch"
  }
}

module "mta_sts" { // trivy:ignore:AWS-0320
  source             = "../../../modules/mta_sts"
  cloudflare_zone_id = local.cloudflare_zone_id
  cloudflare_comment = "Terrraform managed."
  domain             = var.root_domain
  rua                = "security+tlsrpt@${var.root_domain}"
  policy = {
    mode    = "testing"
    mx      = keys(var.mx_servers)
    max_age = 86400
  }
}

// Resources ===================================================================
// Cloudflare ------------------------------------------------------------------
resource "cloudflare_zone_setting" "root_zone" {
  for_each   = local.cloudflare_zone_settings
  zone_id    = local.cloudflare_zone_id
  setting_id = each.key
  value      = each.value
}

resource "cloudflare_dns_record" "txt" {
  for_each = local.cloudflare_txt_records
  zone_id  = local.cloudflare_zone_id
  name     = "${each.value}.${var.root_domain}"
  content  = each.key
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
  proxied  = false
  comment  = local.cloudflare_comment
  data = {
    flags = each.value.flags
    tag   = each.value.tag
    value = each.value.value
  }
}
