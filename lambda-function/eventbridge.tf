resource "aws_scheduler_schedule" "this" {
  for_each = var.schedules

  name                         = "${var.name}-${each.key}"
  description                  = each.value.description
  schedule_expression          = each.value.expression
  schedule_expression_timezone = each.value.timezone
  state                        = each.value.enabled ? "ENABLED" : "DISABLED"
  start_date                   = each.value.start_date
  end_date                     = each.value.end_date

  flexible_time_window {
    mode                      = each.value.trigger_window_in_minutes == null ? "OFF" : "FLEXIBLE"
    maximum_window_in_minutes = each.value.trigger_window_in_minutes
  }

  target {
    arn      = aws_lambda_function.this.arn
    role_arn = aws_iam_role.scheduler[0].arn
    input    = each.value.input

    retry_policy {
      maximum_retry_attempts       = each.value.max_retry_attempts
      maximum_event_age_in_seconds = each.value.max_event_age_in_seconds
    }

    dynamic "dead_letter_config" {
      for_each = each.value.dlq_arn != null ? [each.value.dlq_arn] : []

      content {
        arn = dead_letter_config.value
      }
    }
  }
}
