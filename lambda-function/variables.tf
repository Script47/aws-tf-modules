variable "name" {
  type        = string
  description = "The function's name"
}

variable "description" {
  type        = string
  default     = ""
  description = "The function's description"
}

# A flag, because Terraform decides whether to create the role while it plans,
# before a role ARN that comes from another resource is known.
variable "create_role" {
  type        = bool
  default     = true
  description = "Whether to create the function's execution role. Set to false to use an existing role, passed in `role_arn`"
}

variable "role_arn" {
  type        = string
  default     = null
  description = "ARN of an existing execution role, used when `create_role` is false. It can come from another resource, such as `aws_iam_role.shared.arn`"

  validation {
    condition     = var.create_role || var.role_arn != null
    error_message = "role_arn must be set when create_role is false."
  }
}

variable "policy_arns" {
  type        = set(string)
  description = "ARNs of policies to attach to the execution role the module creates"
  default     = []
}

variable "inline_policies" {
  type        = map(any)
  description = "Inline policies for the execution role the module creates, keyed by policy name. Each is an object, or JSON text like an aws_iam_policy_document's json"
  default     = {}

  validation {
    condition     = alltrue([for p in values(var.inline_policies) : can(jsondecode(p).Statement) || can(p.Statement)])
    error_message = "Each inline policy must be a policy document with a Statement, as an object or as JSON text."
  }
}

variable "layer_arns" {
  type        = list(string)
  default     = []
  description = "ARNs of the layers to attach"
}

variable "runtime" {
  type        = string
  default     = "nodejs26.x"
  description = "Lambda runtime environment identifier"
}

variable "architectures" {
  type        = set(string)
  default     = ["arm64"]
  description = "A list of the supported architectures"
}

variable "memory_size_in_mb" {
  type        = number
  default     = 128
  description = "Memory for the function"
}

variable "timeout_in_seconds" {
  type        = number
  default     = 3
  description = "How long the function may run"
}

variable "reserved_concurrent_executions" {
  type        = number
  default     = -1
  description = "Concurrent executions reserved for the function; -1 reserves none"
}

variable "env_vars" {
  type        = map(string)
  default     = {}
  description = "Environment variables available to the function"
}

variable "src" {
  type        = string
  description = "The path to your function code"
}

variable "handler" {
  type        = string
  description = "The function's entrypoint"
}

variable "logs" {
  type = object({
    enabled           = optional(bool, true)
    format            = optional(string, "Text") # Text, JSON
    retention_in_days = optional(number, 30)
    app_log_level     = optional(string, null) # TRACE, DEBUG, INFO, WARN, ERROR, FATAL
    system_log_level  = optional(string, null) # DEBUG, INFO, WARN
  })
  default = {}
}

variable "permissions" {
  type = map(object({
    action     = string
    principal  = string
    source_arn = optional(string, null)
  }))
  default = {}
}

variable "async_invocation" {
  type = object({
    enabled                  = optional(bool, false)
    max_retry_attempts       = optional(number, 2)
    max_event_age_in_seconds = optional(number, 3600)
    failure_destination_arn  = optional(string, null)
    success_destination_arn  = optional(string, null)
  })
  default     = {}
  description = "Retries and destinations for asynchronous invocations, such as from S3, SNS, or a schedule"
}

variable "tags" {
  type        = map(string)
  description = "The tags to apply to all resources created"
  default     = {}
}

variable "schedules" {
  type = map(object({
    expression                = string                  # cron(...), rate(...), or at(...)
    timezone                  = optional(string, "UTC") # e.g. Europe/London
    description               = optional(string)
    enabled                   = optional(bool, true)
    input                     = optional(string) # JSON passed to the function as its event
    start_date                = optional(string) # e.g. 2027-01-01T00:00:00Z
    end_date                  = optional(string)
    trigger_window_in_minutes = optional(number)        # AWS's "flexible time window": each run fires at a random time up to this many minutes after the scheduled time; null fires on time
    max_retry_attempts        = optional(number, 185)   # retries if a run cannot be delivered to the function
    max_event_age_in_seconds  = optional(number, 86400) # how long to keep retrying delivery
    dlq_arn                   = optional(string)        # SQS queue for runs that could not be delivered
  }))
  default     = {}
  description = "EventBridge Scheduler schedules that invoke the function, keyed by a short name"

  validation {
    condition     = alltrue([for s in values(var.schedules) : can(regex("^(cron|rate|at)[(].+[)]$", s.expression))])
    error_message = "Each schedule expression must be cron(...), rate(...), or at(...)."
  }
}
