resource "aws_budgets_budget" "cost_budget" {
  name              = "cost-budget"
  budget_type       = "COST"
  time_period_start = "2026-12-15_12:00"
  time_unit         = "MONTHLY"
  limit_amount      = "100"
  limit_unit        = "USD"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["munacopy@gmail.com"]
  }
  tags = {
    name = "costs"
  }
}

resource "aws_budgets_budget" "usage_budget" {
  name              = "usage-budget"
  budget_type       = "USAGE"
  time_period_start = "2026-12-15_12:00"
  time_unit         = "MONTHLY"
  limit_amount      = "3"
  limit_unit        = "GB"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["munacopy@gmail.com"]
  }

  tags = {
    name = "costs"
  }
}
