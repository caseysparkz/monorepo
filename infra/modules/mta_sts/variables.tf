/* Variables */

variable "cloudflare_zone_id" {
  description = "Zone ID of the Cloudflare zone to edit."
  type        = string
  sensitive   = true
}

variable "cloudflare_comment" {
  description = "Default comment to be applied to all Cloudflare records."
  type        = string
  sensitive   = false
  default     = ""
}

variable "cloudflare_tags" {
  description = "Default tags to be applied to all Cloudflare records."
  type        = list(string)
  sensitive   = false
  default     = []
}

variable "domain" {
  description = "Domain to apply policy to."
  type        = string
  sensitive   = false
}

variable "policy" {
  description = "The MTA-STS policy to apply."
  sensitive   = false
  type = object({
    mode    = string
    mx      = list(string)
    max_age = number
  })

  validation {
    condition     = contains(["none", "testing", "enforce"], var.policy.mode)
    error_message = "var.policy.mode must be one of ['none', 'testing', 'enforce']"
  }
}

variable "rua" {
  description = "Email address to receive RUA reports."
  sensitive   = false
  type        = string
}

variable "ttl" {
  description = "TTL to apply to all DNS records."
  sensitive   = false
  type        = string
  default     = 1 // auto
}
