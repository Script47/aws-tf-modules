resource "aws_iam_role" "role" {
  name               = var.name
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "policy" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.role.id
  policy = jsonencode(each.value)
}

resource "aws_iam_role_policy_attachment" "policies" {
  for_each = var.policy_arns

  role       = aws_iam_role.role.name
  policy_arn = each.value
}
