variable "zone_id" {
  type        = string
  description = "The ID of the hosted zone"
  default     = null

  validation {
    condition     = !var.create_dns_records || var.zone_id != null
    error_message = "zone_id must be provided when create_dns_records is true."
  }
}

# A flag, because Terraform decides whether to create the records while it plans,
# before a zone ID that comes from another resource is known.
variable "create_dns_records" {
  type        = bool
  default     = true
  description = "Whether to create the DNS records in the Route 53 zone `zone_id`. Set to false to add them elsewhere, using the `dns` output"
}

variable "domain" {
  type        = string
  description = "The domain name"
}

variable "domain_verification" {
  type = object({
    ttl_in_seconds = optional(number, 600)
  })
  default = {}
}

variable "dkim" {
  type = object({
    enabled        = optional(bool, true)
    ttl_in_seconds = optional(number, 600)
  })
  default = {}
}

variable "spf" {
  type = object({
    enabled        = optional(bool, false)
    includes       = optional(list(string), ["amazonses.com"])
    all            = optional(string, "~all")
    ttl_in_seconds = optional(number, 600)
  })
  default = {}

  validation {
    condition     = contains(["~all", "-all"], var.spf.all)
    error_message = "spf.all must be one of ~all or -all."
  }
}

variable "dmarc" {
  type = object({
    enabled        = optional(bool, false)
    policy         = optional(string, "v=DMARC1; p=reject;")
    ttl_in_seconds = optional(number, 600)
  })
  default = {}
}
