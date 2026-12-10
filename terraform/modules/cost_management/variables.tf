variable "prefix" {
  type = string
}

variable "subscription_id" {
  type = string
}

variable "alert_email" {
  type = string
}

variable "monthly_budget_usd" {
  type    = number
  default = 10
}

variable "budget_start_date" {
  description = "Must be the first day of a month"
  type        = string
  default     = "2026-12-01T00:00:00Z"
}