# Guardrails

This module sets account-wide guardrails that harden an AWS account:

- EBS encryption by default
- S3 public access blocked for the whole account

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "guardrails" {
  source = "github.com/script47/aws-tf-modules//guardrails?ref=vX.Y.Z"

  ebs = {
    encryption_by_default = true
  }

  s3 = {
    public_access_block = {
      enabled                 = true
      block_public_acls       = true
      block_public_policy     = true
      ignore_public_acls      = true
      restrict_public_buckets = true
    }
  }
}
```
