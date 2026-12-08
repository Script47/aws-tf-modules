locals {
  origin_id                   = "s3-static-site"
  bucket_regional_domain_name = var.create_bucket ? aws_s3_bucket.this[0].bucket_regional_domain_name : data.aws_s3_bucket.user_created[0].bucket_regional_domain_name
  oac_name = replace(
    replace("${local.bucket_name}-${replace(local.origin_path, "/", "-")}-oac", "--", "-"),
    "/[^a-zA-Z0-9.-]/",
    ""
  )
  rhp_name = "${local.primary_domain_normalised}-cf-rhp"
  primary_domain_normalised = replace(
    replace(local.primary_domain, "/\\*\\./", ""), # remove wildcard prefix
    "/[^a-zA-Z0-9-]/", "-"                         # replace anything else with -
  )
}

resource "aws_cloudfront_distribution" "this" {
  comment             = "Distribution for ${local.primary_domain}"
  aliases             = var.domains
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"

  viewer_certificate {
    acm_certificate_arn            = aws_acm_certificate.this.arn
    ssl_support_method             = "sni-only"
    minimum_protocol_version       = var.viewer_certificate.minimum_protocol_version
    cloudfront_default_certificate = false
  }

  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction.type
      locations        = var.geo_restriction.locations
    }
  }

  origin {
    origin_id                = local.origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id
    domain_name              = local.bucket_regional_domain_name
    origin_path              = local.origin_path
  }

  default_cache_behavior {
    target_origin_id           = local.origin_id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.this.id

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"

    # Gzip only: Brotli needs a cache policy in place of forwarded_values.
    compress = true
  }

  dynamic "custom_error_response" {
    for_each = var.custom_error_responses

    content {
      error_code            = tonumber(custom_error_response.key)
      response_code         = custom_error_response.value.status_code
      response_page_path    = custom_error_response.value.page_path
      error_caching_min_ttl = custom_error_response.value.caching_min_ttl_in_seconds
    }
  }

  tags       = var.tags
  depends_on = [aws_acm_certificate_validation.this]
  provider   = aws.default
}

resource "aws_cloudfront_origin_access_control" "this" {
  name                              = local.oac_name
  description                       = "OAC for ${local.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
  provider                          = aws.default
}

resource "aws_cloudfront_response_headers_policy" "this" {
  name    = local.rhp_name
  comment = "Response headers policy for ${local.primary_domain}"

  dynamic "cors_config" {
    for_each = var.cors.enabled ? [var.cors] : []

    content {
      access_control_allow_credentials = cors_config.value.allow_credentials

      access_control_allow_headers {
        items = cors_config.value.allow_headers
      }

      access_control_allow_methods {
        items = cors_config.value.allow_methods
      }

      access_control_allow_origins {
        items = cors_config.value.allow_origins
      }

      origin_override = cors_config.value.origin_override
    }
  }

  security_headers_config {
    dynamic "content_security_policy" {
      for_each = var.content_security_policy == "" ? [] : [var.content_security_policy]

      content {
        content_security_policy = content_security_policy.value
        override                = true
      }
    }

    content_type_options {
      override = true
    }

    frame_options {
      frame_option = "DENY"
      override     = true
    }

    referrer_policy {
      referrer_policy = "strict-origin"
      override        = true
    }

    strict_transport_security {
      access_control_max_age_sec = var.hsts.max_age_in_seconds
      include_subdomains         = var.hsts.include_subdomains
      preload                    = false
      override                   = true
    }
  }

  provider = aws.default
}
