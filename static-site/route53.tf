resource "aws_route53_zone" "this" {
  count = local.create_hosted_zone ? 1 : 0
  name  = coalesce(var.hosted_zone_name, local.primary_domain)
  tags  = var.tags
}

#############################################
# Validation for the ACM cert
#############################################
resource "aws_route53_record" "acm_records" {
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
    if contains(local.internal_domains, dvo.domain_name)
  }

  zone_id = try(aws_route53_zone.this[0].zone_id, data.aws_route53_zone.this[0].zone_id)
  type    = each.value.type
  name    = each.value.name
  records = [each.value.record]
  ttl     = 60

  allow_overwrite = true

  provider = aws.default
}

#############################################
# Setup the A and AAAA records for your custom domain
# (AAAA because the distribution has IPv6 enabled)
#############################################
resource "aws_route53_record" "static_site_a_record" {
  count = length(local.internal_domains)

  zone_id = try(aws_route53_zone.this[0].zone_id, data.aws_route53_zone.this[0].zone_id)
  type    = "A"
  name    = local.internal_domains[count.index]

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false
  }

  allow_overwrite = true

  provider = aws.default
}

resource "aws_route53_record" "static_site_aaaa_record" {
  count = length(local.internal_domains)

  zone_id = try(aws_route53_zone.this[0].zone_id, data.aws_route53_zone.this[0].zone_id)
  type    = "AAAA"
  name    = local.internal_domains[count.index]

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false
  }

  allow_overwrite = true

  provider = aws.default
}
