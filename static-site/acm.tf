resource "aws_acm_certificate" "this" {
  domain_name               = local.primary_domain
  subject_alternative_names = var.domains
  validation_method         = "DNS"
  tags                      = var.tags
  provider                  = aws.acm

  lifecycle {
    create_before_destroy = true
  }
}

# Waits until the certificate is issued. A domain hosted elsewhere needs its
# validation record added there first (see external_validation_records).
resource "aws_acm_certificate_validation" "this" {
  certificate_arn = aws_acm_certificate.this.arn
  provider        = aws.acm

  depends_on = [aws_route53_record.acm_records]
}
