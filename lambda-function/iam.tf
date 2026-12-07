resource "aws_iam_role" "lambda" {
  count = var.create_role ? 1 : 0

  name = "${var.name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      },
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "multiple" {
  for_each = var.create_role ? local.policy_arns : toset([])

  role       = local.role_name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "this" {
  for_each = var.create_role ? var.inline_policies : {}

  role   = local.role_name
  name   = each.key
  policy = jsonencode(each.value)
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
