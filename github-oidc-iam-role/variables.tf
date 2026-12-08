variable "name" {
  type        = string
  default     = null
  description = "Name of the IAM role. Defaults to a name AWS generates"
}

variable "policy_arns" {
  type        = set(string)
  default     = []
  description = "ARNs of policies to attach to the role"
}

variable "inline_policies" {
  type        = map(any)
  default     = {}
  description = "Inline policies for the role, keyed by policy name. Each is an object, or JSON text like an aws_iam_policy_document's json"

  validation {
    condition     = alltrue([for p in values(var.inline_policies) : can(jsondecode(p).Statement) || can(p.Statement)])
    error_message = "Each inline policy must be a policy document with a Statement, as an object or as JSON text."
  }
}

variable "sub" {
  type        = set(string)
  default     = []
  description = "Patterns for GitHub's `sub` claim that may assume the role, such as `repo:my-owner/my-repo:ref:refs/heads/main`"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags for every resource the module creates"
}
