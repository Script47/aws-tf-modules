locals {
  create_hosted_zone = var.create_hosted_zone
  hosted_zone_domain = trimsuffix(local.create_hosted_zone ? coalesce(var.hosted_zone_name, local.primary_domain) : data.aws_route53_zone.this[0].name, ".")
  primary_domain     = var.domains[0]

  # Domains in the hosted zone get their DNS records from the module.
  # Any other domain is hosted elsewhere and its records are added there.
  internal_domains = [
    for d in var.domains : d
    if d == local.hosted_zone_domain || endswith(d, ".${local.hosted_zone_domain}")
  ]
  bucket_name = var.bucket_name == "" ? local.primary_domain : var.bucket_name
  origin_path = var.origin_path == "" ? "" : var.origin_path
}
