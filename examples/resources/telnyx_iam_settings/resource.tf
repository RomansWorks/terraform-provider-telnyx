resource "telnyx_iam_settings" "this" {
  enabled = true

  v2_api_key_rules = {
    max_lifetime_days = 90
    require_scope     = true
  }

  service_account_token_rules = {
    max_lifetime_days = 30
  }
}
