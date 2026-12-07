output "dkim" {
  value = var.dkim.enabled ? [
    for token in aws_ses_domain_dkim.this[0].dkim_tokens : {
      type  = "CNAME"
      name  = "${token}._domainkey.${var.domain}"
      value = "${token}.dkim.amazonses.com"
      ttl   = var.dkim.ttl_in_seconds
    }
  ] : []
}
output "dns" {
  value = {
    domain = var.domain
    records = concat(
      [
        {
          type  = "TXT"
          name  = "_amazonses.${var.domain}"
          value = aws_ses_domain_identity.this.verification_token
          ttl   = var.domain_verification.ttl_in_seconds
        }
      ],

      var.dkim.enabled ? [
        for token in aws_ses_domain_dkim.this[0].dkim_tokens : {
          type  = "CNAME"
          name  = "${token}._domainkey.${var.domain}"
          value = "${token}.dkim.amazonses.com"
          ttl   = var.dkim.ttl_in_seconds
        }
      ] : [],

      var.spf.enabled ? [{
        type = "TXT"
        name = var.domain
        value = join(
          " ",
          concat(
            ["v=spf1"],
            [for d in var.spf.includes : "include:${d}"],
            [var.spf.all]
          )
        )
        ttl = var.spf.ttl_in_seconds
      }] : [],

      var.dmarc.enabled ? [{
        type  = "TXT"
        name  = "_dmarc.${var.domain}"
        value = var.dmarc.policy
        ttl   = var.dmarc.ttl_in_seconds
      }] : []
    )
  }
}
