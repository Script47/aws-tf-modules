locals {
  output_dir        = "${path.root}/build/lambda/functions"
  output_path       = "${local.output_dir}/${var.name}"
  account_id        = split(":", aws_lambda_function.this.arn)[4]
  schedule_dlq_arns = distinct(compact([for s in values(var.schedules) : s.dlq_arn]))
}

data "archive_file" "func" {
  type        = "zip"
  source_dir  = var.src
  output_path = local.output_path
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "scheduler_assume_role" {
  count = local.create_scheduler_role ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

data "aws_iam_policy_document" "scheduler" {
  count = local.create_scheduler_role ? 1 : 0

  statement {
    effect    = "Allow"
    actions   = ["lambda:InvokeFunction"]
    resources = [aws_lambda_function.this.arn, "${aws_lambda_function.this.arn}:*"]
  }

  dynamic "statement" {
    for_each = length(local.schedule_dlq_arns) > 0 ? [1] : []

    content {
      effect    = "Allow"
      actions   = ["sqs:SendMessage"]
      resources = local.schedule_dlq_arns
    }
  }
}
