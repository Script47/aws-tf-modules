locals {
  create_scheduler_role = length(var.schedules) > 0
}
