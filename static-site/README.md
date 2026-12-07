# Static Site

This module allows you to setup a static site with the following features:

- S3 bucket for static content (secure, private access only via CloudFront OAC)
- CloudFront distribution with TLS certificate (ACM) and full domain aliasing
  - Automatic DNS validation for ACM via Route 53
  - Optional creation of Route 53 Hosted Zone (or reuse an existing one)
  - Multi-domain support
  - Automatic gzip compression of text files (JS, CSS, HTML, JSON, SVG)
  - Content Security Policy (CSP) header, with a baseline policy by default
- Fallback support for SPA (`403 → 200 /index.html` and `404 → 200 /index.html`)
- Resource tagging for manageable resources

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "static_site" {
  source = "github.com/script47/aws-tf-modules//static-site?ref=vX.Y.Z"

  bucket_name = "example.org"
  hosted_zone = "my-hosted-zone"
  domains = ["example.org"]

  geo_restriction = {
    type = "none"
    locations = []
  }

  viewer_certificate = {
    minimum_protocol_version = "TLSv1.2_2025"
  }

  cors_config = {
    access_control_allow_credentials = false
    access_control_allow_headers     = ["*"]
    access_control_allow_methods     = ["GET", "HEAD", "OPTIONS"]
    access_control_allow_origins     = ["*"]
    origin_override                  = true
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

## Content Security Policy

`content_security_policy` sets the `Content-Security-Policy` header. It defaults to a baseline that suits most sites:

```
object-src 'none'; base-uri 'self'; frame-ancestors 'none'; upgrade-insecure-requests
```

The baseline does not restrict scripts, as that depends on the site. To add `script-src` or other directives, include the baseline with them, as in the example above. Set it to `""` to send no header.
