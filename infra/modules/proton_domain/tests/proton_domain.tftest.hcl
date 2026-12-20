###############################################################################
# Proton Domain Tests
#

# Mocks =======================================================================
mock_provider "cloudflare" {
  source = "./tests/mocks/cloudflare"
}

# Variables ===================================================================
variables {
  cloudflare_zone_id = "mock-zone-id"
  domain             = "test.com"
  txt_verification   = "protonmail-verification=mock-token"
  dkim_record = {
    "protonmail._domainkey"  = "protonmail.domainkey.mock.dkim.amazonses.com"
    "protonmail2._domainkey" = "protonmail2.domainkey.mock.dkim.amazonses.com"
    "protonmail3._domainkey" = "protonmail3.domainkey.mock.dkim.amazonses.com"
  }
}

# Tests =======================================================================
run "cloudflare_dns_records" {
  command = plan

  assert {
    condition     = cloudflare_dns_record.txt_dmarc.content == "v=DMARC1;p=quarantine"
    error_message = "Invalid DMARC record content."
  }

  assert {
    condition     = cloudflare_dns_record.txt_dmarc.type == "TXT"
    error_message = "DMARC record should be TXT type."
  }

  assert {
    condition     = cloudflare_dns_record.txt_verify.content == var.txt_verification
    error_message = "Invalid verification record content."
  }

  assert {
    condition     = cloudflare_dns_record.txt_spf.content == "v=spf1 include:_spf.protonmail.ch ~all"
    error_message = "Invalid SPF record content."
  }

  assert {
    condition = alltrue([
      for key, record in cloudflare_dns_record.cname_dkim :
      record.type == "CNAME"
    ])
    error_message = "DKIM records should be CNAME type."
  }

  assert {
    condition     = cloudflare_dns_record.txt_dmarc.name == "_dmarc.test.com"
    error_message = "DMARC record should be on _dmarc subdomain."
  }
}
