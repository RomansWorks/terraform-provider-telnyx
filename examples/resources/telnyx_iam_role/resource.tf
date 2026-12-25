resource "telnyx_iam_role" "number_ops" {
  name        = "number-ops"
  description = "Orders and configures phone numbers"
}

resource "telnyx_iam_role_statement" "numbers" {
  role_id = telnyx_iam_role.number_ops.id
  effect  = "allow"
  actions = ["number_order.*", "phone_number.*"]

  conditions = {
    ip = ["203.0.113.0/24"]
  }
}
