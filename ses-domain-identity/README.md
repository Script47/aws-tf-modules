# SES Domain Identity

This module sets up an SES domain identity with the following features:

- Domain verification
- DKIM
- SPF
- DMARC

## Usage

### With a literal zone ID

```hcl
module "ses_domain_identity" {
  source = "github.com/script47/aws-tf-modules//ses-domain-identity?ref=vX.Y.Z"

  zone_id = "zone-id"
  domain  = "example.org"

  domain_verification = {
    ttl_in_seconds = 600
  }

  dkim = {
    enabled        = true
    ttl_in_seconds = 600
  }

  spf = {
    enabled        = true
    includes       = ["amazonses.com"] # amazonses.com is default
    all            = "~all"
    ttl_in_seconds = 600
  }

  dmarc = {
    enabled        = true
    policy         = "v=DMARC1; p=reject;"
    ttl_in_seconds = 600
  }
}
```

### With a zone from the same configuration

`zone_id` can come from a zone created in the same configuration, such as `aws_route53_zone.zone.zone_id`.

```hcl
module "ses_domain_identity" {
  source = "github.com/script47/aws-tf-modules//ses-domain-identity?ref=vX.Y.Z"

  zone_id = aws_route53_zone.zone.zone_id
  domain  = "example.org"
}
```

### Without DNS management

To create the SES domain identity and add its DNS records elsewhere, set `create_dns_records = false` and leave out `zone_id`. The `dns` output lists the records to add.

```hcl
module "ses_domain_identity" {
  source = "github.com/script47/aws-tf-modules//ses-domain-identity?ref=vX.Y.Z"

  create_dns_records = false
  domain             = "example.org"
}
```

See `variables.tf` for the full argument reference.
