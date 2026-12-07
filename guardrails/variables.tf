variable "ebs" {
  type = object({
    encryption_by_default = optional(bool, true)
  })
  default     = {}
  description = "Account-wide EBS settings"
}

variable "s3" {
  description = "S3 account-level config"
  type = object({
    public_access_block = optional(object({
      enabled                 = optional(bool, true)
      block_public_acls       = optional(bool, true)
      block_public_policy     = optional(bool, true)
      ignore_public_acls      = optional(bool, true)
      restrict_public_buckets = optional(bool, true)
    }), {})
  })
  default = {}
}
