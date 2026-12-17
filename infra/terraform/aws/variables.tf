variable "region" {
  type    = string
  default = "ap-northeast-1"
}

variable "domain" {
  description = "Domain registered in Route 53 (its hosted zone is created by the registration)."
  type        = string
}

variable "instance_type" {
  description = "Graviton (arm64). t4g.micro (1 GiB + swap) fits the 3,000 JPY budget for compose; move to t4g.small (2 GiB) for k3s."
  type        = string
  default     = "t4g.micro"
}

variable "monthly_budget_usd" {
  description = "AWS Budgets limit. 20 USD is roughly 3,000 JPY."
  type        = number
  default     = 20
}

variable "alert_email" {
  description = "Where AWS Budgets sends 50/80/100% notifications."
  type        = string
}
