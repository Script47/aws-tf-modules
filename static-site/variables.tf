variable "domains" {
  type        = list(string)
  description = "Domains for the site. The first is the primary domain, used to name the bucket and the hosted zone when the module creates them"

  validation {
    condition     = length(var.domains) > 0
    error_message = "domains requires at least one domain to be specified"
  }
}

# A flag, because Terraform decides whether to create the bucket while it plans,
# before a bucket name that comes from another resource is known.
variable "create_bucket" {
  type        = bool
  default     = true
  description = "Whether to create the S3 bucket. Set to false to use an existing bucket, named in `bucket_name`"
}

variable "bucket_name" {
  type        = string
  default     = ""
  description = "Name of the S3 bucket for the site's files. Defaults to the primary domain"
}

variable "origin_path" {
  type        = string
  default     = ""
  description = "Folder inside the bucket that holds the site's files, for a bucket shared by several sites"
}

# A flag, because Terraform decides whether to create the zone while it plans,
# before a zone name that comes from another resource is known.
variable "create_hosted_zone" {
  type        = bool
  default     = false
  description = "Whether to create the Route 53 hosted zone. Leave false to use an existing zone, named in `hosted_zone_name`"
}

variable "hosted_zone_name" {
  type        = string
  default     = null
  description = "Name of the Route 53 hosted zone for the domains. When the module creates the zone, it defaults to the primary domain"

  validation {
    condition     = var.create_hosted_zone || var.hosted_zone_name != null
    error_message = "hosted_zone_name must be set when create_hosted_zone is false."
  }
}

variable "geo_restriction" {
  type = object({
    type      = optional(string, "none")
    locations = optional(list(string), [])
  })
  default     = {}
  description = "Countries the CloudFront distribution allows or blocks"
}

variable "viewer_certificate" {
  type = object({
    minimum_protocol_version = optional(string, "TLSv1.2_2025")
  })
  default     = {}
  description = "TLS settings for visitors' connections to CloudFront"
}

variable "cors" {
  type = object({
    enabled           = optional(bool, true)
    allow_credentials = optional(bool, false)
    allow_headers     = optional(set(string), ["*"])
    allow_methods     = optional(set(string), ["GET", "HEAD", "OPTIONS"])
    allow_origins     = optional(set(string), ["*"])
    origin_override   = optional(bool, true)
  })
  default     = {}
  description = "CORS headers that CloudFront adds to responses"
}

variable "hsts" {
  type = object({
    max_age_in_seconds = optional(number, 31536000) # one year
    include_subdomains = optional(bool, true)
  })
  default     = {}
  description = "How long browsers remember to use HTTPS only, and whether that applies to every subdomain too"
}

variable "custom_error_responses" {
  type = map(object({
    status_code                = optional(number)    # the status the visitor receives
    page_path                  = optional(string)    # the page served instead
    caching_min_ttl_in_seconds = optional(number, 0) # how long CloudFront keeps the error before asking the bucket again
  }))
  default = {
    "403" = { status_code = 200, page_path = "/index.html" }
    "404" = { status_code = 200, page_path = "/index.html" }
  }
  description = "What CloudFront returns for each error code, keyed by the code. The default serves /index.html with 200 for 403 and 404, for single-page apps"

  validation {
    condition = alltrue([
      for code, r in var.custom_error_responses :
      can(regex("^[45][0-9][0-9]$", code)) && ((r.status_code == null) == (r.page_path == null))
    ])
    error_message = "Each key must be a 4xx or 5xx error code, and status_code and page_path must be set together."
  }
}

variable "content_security_policy" {
  type        = string
  description = "Value of the Content-Security-Policy header. Defaults to a baseline policy; set to an empty string to send no header"
  default     = "object-src 'none'; base-uri 'self'; frame-ancestors 'none'; upgrade-insecure-requests"

  validation {
    condition     = length(var.content_security_policy) <= 1783
    error_message = "content_security_policy can be at most 1783 characters, the CloudFront limit"
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags for every resource the module creates"
}
