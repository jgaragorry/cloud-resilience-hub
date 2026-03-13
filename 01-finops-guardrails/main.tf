provider "aws" {
  region = "us-east-1"
}

resource "aws_budgets_budget" "cost_limit" {
  name         = "presupuesto-mensual-free-tier"
  budget_type  = "COST"
  limit_amount = "1.0"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = ["jgaragorry@gmail.com"] # CAMBIA ESTO
  }
}
