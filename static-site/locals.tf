locals {
  create_hosted_zone = var.hosted_zone == ""
  hosted_zone_domain = trimsuffix(local.create_hosted_zone ? local.primary_domain : data.aws_route53_zone.this[0].name, ".")
  primary_domain     = var.domains[0]
  primary_domain_normalised = replace(
    replace(local.primary_domain, "/\\*\\./", ""), # remove wildcard prefix
    "/[^a-zA-Z0-9-]/", "-"                         # replace anything else with -
  )

  # Domains in the hosted zone get their DNS records from the module.
  # Any other domain is hosted elsewhere and its records are added there.
  internal_domains = [
    for d in var.domains : d
    if d == local.hosted_zone_domain || endswith(d, ".${local.hosted_zone_domain}")
  ]

  bucket_name = var.bucket_name == "" ? local.primary_domain : var.bucket_name
  bucket_arn  = var.create_bucket ? aws_s3_bucket.this[0].arn : data.aws_s3_bucket.user_created[0].arn
}
