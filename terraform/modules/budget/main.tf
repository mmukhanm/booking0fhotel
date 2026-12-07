# Budget Alert: письма администраторам биллинга на 50/80/100% месячного бюджета
resource "google_billing_budget" "this" {
  billing_account = var.billing_account
  display_name    = "hotel-booking-${var.env}-budget"

  budget_filter {
    projects               = ["projects/${var.project_number}"]
    credit_types_treatment = "EXCLUDE_ALL_CREDITS" # считать расходы даже при бесплатном гранте
  }

  amount {
    specified_amount {
      currency_code = var.currency
      units         = tostring(var.amount)
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 0.8
  }
  threshold_rules {
    threshold_percent = 1.0
  }
}
