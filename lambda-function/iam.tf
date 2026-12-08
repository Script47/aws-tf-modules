locals {
  role_name = var.create_role ? aws_iam_role.lambda[0].name : basename(var.role_arn)
  policy_arns = setunion(
    var.policy_arns,
    var.logs.enabled ? [
      "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
    ] : []
  )
}

resource "aws_iam_role" "lambda" {
  count = var.create_role ? 1 : 0

  name               = "${var.name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "multiple" {
  for_each = var.create_role ? local.policy_arns : toset([])

  role       = local.role_name
  policy_arn = each.value
}

# Each policy can be an object or JSON text: JSON is decoded first, so it isn't encoded twice
resource "aws_iam_role_policy" "this" {
  for_each = var.create_role ? var.inline_policies : {}

  role   = local.role_name
  name   = each.key
  policy = jsonencode(try(jsondecode(each.value), each.value))
}

resource "aws_iam_role" "scheduler" {
  count = local.create_scheduler_role ? 1 : 0

  name               = "${var.name}-scheduler"
  assume_role_policy = data.aws_iam_policy_document.scheduler_assume_role[0].json
  tags               = var.tags
}

resource "aws_iam_role_policy" "scheduler" {
  count = local.create_scheduler_role ? 1 : 0

  name   = "invoke-function"
  role   = aws_iam_role.scheduler[0].id
  policy = data.aws_iam_policy_document.scheduler[0].json
}
