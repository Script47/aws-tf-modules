output "role" {
  value = {
    arn  = aws_iam_role.role.arn
    id   = aws_iam_role.role.id
    name = aws_iam_role.role.name
  }
}

output "inline_policies" {
  value = {
    for k, p in aws_iam_role_policy.policy : k => {
      id   = p.id
      name = p.name
    }
  }
}
