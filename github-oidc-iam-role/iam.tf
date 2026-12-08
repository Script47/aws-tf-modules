resource "aws_iam_role" "role" {
  name               = var.name
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
  tags               = var.tags
}

# Each policy can be an object or JSON text: JSON is decoded first, so it isn't encoded twice
resource "aws_iam_role_policy" "policy" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.role.id
  policy = jsonencode(try(jsondecode(each.value), each.value))
}

resource "aws_iam_role_policy_attachment" "policies" {
  for_each = var.policy_arns

  role       = aws_iam_role.role.name
  policy_arn = each.value
}
