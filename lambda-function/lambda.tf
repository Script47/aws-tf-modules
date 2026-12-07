locals {
  role_arn = var.create_role ? aws_iam_role.lambda[0].arn : var.role_arn
}

resource "aws_lambda_function" "this" {
  function_name                  = var.name
  description                    = var.description
  role                           = local.role_arn
  runtime                        = var.runtime
  architectures                  = var.architectures
  memory_size                    = var.memory_size_in_mb
  timeout                        = var.timeout_in_seconds
  reserved_concurrent_executions = var.reserved_concurrent_executions
  layers                         = var.layer_arns
  handler                        = var.handler

  filename         = data.archive_file.func.output_path
  source_code_hash = data.archive_file.func.output_base64sha256

  environment {
    variables = var.env_vars
  }

  dynamic "logging_config" {
    for_each = var.logs.enabled ? [1] : []

    content {
      log_group             = aws_cloudwatch_log_group.this[0].name
      log_format            = var.logs.format
      application_log_level = var.logs.app_log_level
      system_log_level      = var.logs.system_log_level
    }
  }

  tags = var.tags
}

resource "aws_lambda_permission" "permissions" {
  for_each = var.permissions

  statement_id  = each.key
  action        = each.value.action
  function_name = aws_lambda_function.this.function_name
  principal     = each.value.principal
  source_arn    = each.value.source_arn
}

resource "aws_lambda_function_event_invoke_config" "invoke_config" {
  count = var.async_invocation.enabled ? 1 : 0

  function_name                = aws_lambda_function.this.function_name
  maximum_retry_attempts       = var.async_invocation.max_retry_attempts
  maximum_event_age_in_seconds = var.async_invocation.max_event_age_in_seconds

  dynamic "destination_config" {
    for_each = (
      var.async_invocation.success_destination_arn != null ||
      var.async_invocation.failure_destination_arn != null
    ) ? [1] : []

    content {
      dynamic "on_success" {
        for_each = var.async_invocation.success_destination_arn != null ? [1] : []

        content {
          destination = var.async_invocation.success_destination_arn
        }
      }

      dynamic "on_failure" {
        for_each = var.async_invocation.failure_destination_arn != null ? [1] : []

        content {
          destination = var.async_invocation.failure_destination_arn
        }
      }
    }
  }
}
