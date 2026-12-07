# GitHub OIDC IAM Role

This module sets up an IAM role that GitHub Actions can assume through OIDC.

- Trust policy limited to the GitHub `sub` patterns you list

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "oidc_github_iam_role" {
  source = "github.com/script47/aws-tf-modules//github-oidc-iam-role?ref=vX.Y.Z"

  name = "my-role"

  inline_policies = {
    my-policy = {
      Version = "2012-10-17"
      Statement = [
        {
          Sid      = "FullAccess"
          Effect   = "Allow"
          Action   = ["s3:*"]
          Resource = ["*"]
        },
        {
          Sid    = "DenyCustomerBucket"
          Effect = "Deny"
          Action = ["s3:*"]
          Resource = [
            "arn:aws:s3:::customer",
            "arn:aws:s3:::customer/*"
          ]
        }
      ]
    }
  }

  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
  ]

  sub = [
    "repo:my-owner/my-repo:ref:*"
  ]

  tags = {
    Project     = "my-project"
    Service     = "my-service"
    Environment = "production"
  }
}
```
