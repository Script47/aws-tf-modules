# Static Site

This module sets up a static site with the following features:

- S3 bucket for static content (secure, private access only via CloudFront OAC)
- CloudFront distribution with TLS certificate (ACM) and full domain aliasing
  - Automatic DNS validation for ACM via Route 53
  - Optional creation of Route 53 Hosted Zone (or reuse an existing one)
  - Multi-domain support
  - Automatic gzip compression of text files (JS, CSS, HTML, JSON, SVG)
  - Content Security Policy (CSP) header, with a baseline policy by default
  - HSTS header for one year, including subdomains, by default
- Custom error pages per error code, defaulting to single-page app fallback (`403 → 200 /index.html` and `404 → 200 /index.html`)
- Resource tagging for manageable resources

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "static_site" {
  source = "github.com/script47/aws-tf-modules//static-site?ref=vX.Y.Z"

  domains          = ["example.org", "www.example.org"]
  hosted_zone_name = "example.org"

  geo_restriction = {
    type      = "none"
    locations = []
  }

  viewer_certificate = {
    minimum_protocol_version = "TLSv1.2_2025"
  }

  cors = {
    enabled           = true
    allow_credentials = false
    allow_headers     = ["*"]
    allow_methods     = ["GET", "HEAD", "OPTIONS"]
    allow_origins     = ["*"]
    origin_override   = true
  }

  content_security_policy = "object-src 'none'; base-uri 'self'; frame-ancestors 'none'; upgrade-insecure-requests; script-src 'self'"

  tags = {
    Project     = "my-project"
    Service     = "my-service"
    Environment = "production"
  }

  providers = {
    aws.default = aws
    aws.acm     = aws.useast1
  }
}
```

## Error pages

`custom_error_responses` sets what CloudFront returns for each error code. The default serves `/index.html` with 200 for 403 and 404, so a single-page app can handle its own routes. Setting the map replaces the default, so include every code you want handled.

A file that doesn't exist returns 404, and 403 means the request was refused, for example by `geo_restriction`. To show refused visitors a page of their own:

```hcl
custom_error_responses = {
  "403" = { status_code = 403, page_path = "/unavailable.html" }
  "404" = { status_code = 200, page_path = "/index.html" }
}
```

A refused visitor gets that page for every request, including the page's own styles and scripts. Keep it self-contained, with inline styles and nothing loaded from the site.

## Content Security Policy

`content_security_policy` sets the `Content-Security-Policy` header. It defaults to a baseline that suits most sites:

```
object-src 'none'; base-uri 'self'; frame-ancestors 'none'; upgrade-insecure-requests
```

The baseline does not restrict scripts, as that depends on the site. To add `script-src` or other directives, include the baseline with them, as in the example above. Set it to `""` to send no header.

## Domains hosted elsewhere

The module creates DNS records only for domains in the hosted zone. For a domain whose DNS is hosted elsewhere:

1. Create the certificate first: `terraform apply -target=module.static_site.aws_acm_certificate.this`.
2. Add the records from the `external_validation_records` output at that domain's DNS host.
3. Point the domain at `cloudfront.domain_name` with a CNAME (or an ALIAS record for an apex domain).
4. Run `terraform apply` as usual.

Without step 2, the apply waits until AWS can validate every domain on the certificate.
