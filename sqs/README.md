# SQS

This module sets up an SQS queue:

- Server-side encryption enabled by default (AWS-SSE)
- Requests not made over HTTPS are refused, on the queue and its DLQ
- Optional Dead-Letter Queue (DLQ) with configurable retention and max receive count
- Configurable message visibility, delay, retention, and polling timeouts
- Supports tagging all created resources

## Assumptions

- DLQ is only created if enabled with `dlq.enabled`
- The DLQ name will be the same as the primary queue with a `-dlq` suffix
- The module owns each queue's policy. Pass any statements of your own in `policy`, rather than attaching a separate `aws_sqs_queue_policy`, which would overwrite the module's

## Usage

See `variables.tf` for the full argument reference.

```hcl
module "my_queue" {
  source = "github.com/script47/aws-tf-modules//sqs?ref=vX.Y.Z"

  name                          = "my-queue"
  max_message_size_in_bytes     = 262144
  retention_in_seconds          = 604800
  delivery_delay_in_seconds     = 0
  receive_wait_time_in_seconds  = 20
  visibility_timeout_in_seconds = 30

  dlq = {
    enabled              = true
    max_receive_count    = 5
    retention_in_seconds = 1209600
  }

  tags = {
    Project     = "my-project"
    Service     = "my-service"
    Environment = "production"
  }
}
```

### With your own policy statements

Statements passed in `policy` are merged into the queue's policy, alongside the rule that refuses requests not made over HTTPS. `policy` can be an object, or JSON text such as `data.aws_iam_policy_document.sns.json`. For example, to let an SNS topic send to the queue:

```hcl
module "my_queue" {
  source = "github.com/script47/aws-tf-modules//sqs?ref=vX.Y.Z"

  name = "my-queue"

  policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowTopic"
        Effect    = "Allow"
        Principal = { Service = "sns.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = "arn:aws:sqs:eu-west-2:123456789012:my-queue"
        Condition = { ArnEquals = { "aws:SourceArn" = aws_sns_topic.events.arn } }
      }
    ]
  }
}
```

## Outputs

| Name   | Description                                                                           |
| ------ | ------------------------------------------------------------------------------------- |
| `arn`  | ARN of the primary SQS queue                                                          |
| `name` | Name of the primary SQS queue                                                         |
| `url`  | URL of the primary SQS queue                                                          |
| `dlq`  | Object with DLQ attributes (`arn`, `name`, `url`) if DLQ is created; `null` otherwise |

## Resources

| Resources                      |
| ------------------------------ |
| `aws_sqs_queue`                |
| `aws_sqs_queue_policy`         |
| `aws_sqs_queue_redrive_policy` |
