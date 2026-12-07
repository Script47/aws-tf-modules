# Lambda Function

This module sets up a Lambda function.

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "fn" {
  source = "github.com/script47/aws-tf-modules//lambda-function?ref=vX.Y.Z"

  name        = "my-lambda-func"
  description = "Some description for my lambda function"

  policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  ]
  inline_policies = {
    s3_access = {
      Version = "2012-10-17"
      Statement = [
        {
          Action   = ["s3:GetObject"]
          Effect   = "Allow"
          Resource = "arn:aws:s3:::my-bucket/*"
        }
      ]
    }
  }
  layer_arns = [
    "arn:aws:lambda:us-east-1:xxxxxxxxxxxx:layer:layer-name:1"
  ]

  runtime                        = "nodejs26.x"
  architectures                  = ["arm64"]
  memory_size_in_mb              = 128
  timeout_in_seconds             = 3
  reserved_concurrent_executions = -1

  env_vars = {
    MY_ENV = "VAR"
  }

  src     = abspath("${path.module}/../dist")
  handler = "index.handler"

  tags = {
    Project     = "my-project"
    Service     = "my-service"
    Environment = "production"
  }
}
```

### With an existing role

By default the module creates the function's execution role and attaches `policy_arns` and `inline_policies` to it. To use a role made elsewhere, set `create_role = false` and pass the role's ARN. The module then attaches no policies, so the role must carry them itself.

```hcl
module "fn" {
  source = "github.com/script47/aws-tf-modules//lambda-function?ref=vX.Y.Z"

  name        = "my-lambda-func"
  create_role = false
  role_arn    = aws_iam_role.shared.arn

  src     = abspath("${path.module}/../dist")
  handler = "index.handler"
}
```

### On a schedule

`schedules` runs the function on EventBridge Scheduler. The module creates the role that lets each schedule invoke the function. See `variables.tf` for the other options, such as `input`, `enabled`, and retries.

`max_retry_attempts` and `max_event_age_in_seconds` cover delivering each run to the function. If the function itself fails, `async_invocation` applies.

```hcl
module "fn" {
  source = "github.com/script47/aws-tf-modules//lambda-function?ref=vX.Y.Z"

  name    = "my-lambda-func"
  src     = abspath("${path.module}/../dist")
  handler = "index.handler"

  schedules = {
    nightly = {
      expression = "cron(0 2 * * ? *)"
      timezone   = "Europe/London"
    }
  }
}
```
