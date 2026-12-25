resource "telnyx_iam_service_account" "ci" {
  name        = "ci-deployer"
  description = "Applies Terraform from CI"
}

resource "telnyx_iam_grant" "ci_number_ops" {
  role_id        = telnyx_iam_role.number_ops.id
  principal_type = "service_account"
  principal_id   = telnyx_iam_service_account.ci.id
}

resource "telnyx_iam_service_account_token" "ci" {
  service_account_id = telnyx_iam_service_account.ci.id
  name               = "ci-token"
}

resource "telnyx_iam_role" "number_ops" {
  name = "number-ops"
}
