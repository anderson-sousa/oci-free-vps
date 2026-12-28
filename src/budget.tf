resource "oci_budget_budget" "alert-billing" {
  amount         = "1.00"
  compartment_id = var.tenancy_ocid
  reset_period   = "MONTHLY"

  description  = "Budget for alerting on billing"
  target_type  = "COMPARTMENT"
  targets      = [var.tenancy_ocid]
  display_name = "alert-billing"
}

resource "oci_budget_alert_rule" "alert-billing-rule" {
  budget_id      = oci_budget_budget.alert-billing.id
  threshold      = 100
  threshold_type = "PERCENTAGE"
  type           = "ACTUAL"
  recipients     = var.alert_email
  message        = "Alert: Your spending has reached 100% of your USD ${oci_budget_budget.alert-billing.amount} budget."
  display_name   = "alert-billing-rule"
}
