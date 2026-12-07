variable "zone_id" {
  type        = string
  description = "The ID of the hosted zone"
  default     = null
}

variable "domains" {
  type        = list(string)
  description = "List of domain names for the certificate. The first is the primary domain (the certificate's domain_name); the rest become subject alternative names"

  validation {
    condition     = length(var.domains) > 0
    error_message = "domains requires at least one domain to be specified"
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "The tags to apply to all resources created"
}
