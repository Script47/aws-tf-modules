locals {
  custom_prefix = startswith(local.origin_path, "/") ? substr(local.origin_path, 1, length(local.origin_path)) : local.origin_path
  bucket_prefix = local.origin_path == "" ? "*" : "${local.custom_prefix}/*"
  bucket_arn    = var.create_bucket ? aws_s3_bucket.this[0].arn : data.aws_s3_bucket.user_created[0].arn
}
data "aws_caller_identity" "current" {}

data "aws_route53_zone" "this" {
  count        = local.create_hosted_zone ? 0 : 1
  name         = var.hosted_zone_name
  private_zone = false
}

data "aws_s3_bucket" "user_created" {
  count  = !var.create_bucket ? 1 : 0
  bucket = var.bucket_name
}

data "aws_iam_policy_document" "cloudfront_to_s3" {
  statement {
    sid       = "AllowCloudFrontToAccessBucket"
    actions   = ["s3:GetObject"]
    resources = ["${local.bucket_arn}/${local.bucket_prefix}"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.this.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  # Lets S3 answer 404 for a missing file rather than 403, so 403 only means a refused request
  statement {
    sid       = "AllowCloudFrontToListBucket"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.this.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}
