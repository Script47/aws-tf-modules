variable "name" {
  type        = string
  description = "The name of your queue"
}

variable "max_message_size_in_bytes" {
  type        = number
  default     = 262144
  description = "Largest message the queue accepts. Defaults to 256 KiB"
}

variable "retention_in_seconds" {
  type        = number
  default     = 604800
  description = "How long a message is kept in the queue. Defaults to 7 days"
}

variable "delivery_delay_in_seconds" {
  type        = number
  default     = 0
  description = "How long a new message is hidden before consumers can receive it (AWS: delay_seconds)"
}

variable "receive_wait_time_in_seconds" {
  type        = number
  default     = 0
  description = "How long a receive call waits for a message before returning empty"
}

variable "visibility_timeout_in_seconds" {
  type        = number
  default     = 30
  description = "How long a received message is hidden from other consumers. If it isn't deleted in that time, it becomes visible again"
}

variable "dlq" {
  type = object({
    enabled              = optional(bool, false)
    max_receive_count    = optional(number, 3)
    retention_in_seconds = optional(number, 1209600)
  })
  default     = {}
  description = "DLQ configuration for your queue"
}

variable "policy" {
  type        = any
  default     = null
  description = "Extra statements for the queue's policy, such as letting SNS send to the queue, as an object or as JSON text like an aws_iam_policy_document's json. They are merged with the module's rule that refuses requests not made over HTTPS"

  validation {
    condition     = var.policy == null || can(jsondecode(var.policy).Statement) || can(var.policy.Statement)
    error_message = "policy must be a policy document with a Statement, as an object or as JSON text."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "The tags to apply to all resources created"
}
