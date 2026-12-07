locals {
  role_arn  = var.create_role ? aws_iam_role.lambda[0].arn : var.role_arn
  role_name = var.create_role ? aws_iam_role.lambda[0].name : basename(var.role_arn)
  policy_arns = setunion(
    var.policy_arns,
    var.logs.enabled ? [
      "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
    ] : []
  )

  create_scheduler_role = length(var.schedules) > 0
  account_id            = split(":", aws_lambda_function.this.arn)[4]
  schedule_dlq_arns     = distinct(compact([for s in values(var.schedules) : s.dlq_arn]))
}
