# account Specification

## Purpose
Manages the Telnyx account itself: sign-in and API access, billing settings and spend limits, managed accounts, the user profile, and the enterprise identity behind Branded Calling and phone number reputation.

## Requirements

### Requirement: Sign-in and API access
The provider SHALL manage `telnyx_authentication_provider` (SAML single sign-on) and `telnyx_oauth_client`. An OAuth client SHALL be identified by `client_id`; its scopes, grant types and redirect URIs SHALL be sets, and its `client_secret` SHALL be sensitive and kept from the create response.

#### Scenario: Confidential client
- **WHEN** a `telnyx_oauth_client` with `client_type = "confidential"` is created
- **THEN** `client_secret` is set in state and marked sensitive, and the next plan is empty

### Requirement: Telephony credential token material
The provider SHALL offer `telnyx_telephony_credential_token_material` as an ephemeral resource reading `GET /telephony_credentials/{id}/token_material`. `kid`, `tel_token` and `signing_secret` SHALL never be stored in state or plan, and `tel_token` and `signing_secret` SHALL be sensitive.

#### Scenario: Pass to a token service
- **WHEN** a configuration opens the ephemeral resource and passes `signing_secret` to a write-only attribute
- **THEN** the secret appears in neither the plan nor the state

### Requirement: Account settings
The provider SHALL manage `telnyx_auto_recharge_preferences` and `telnyx_user_profile` as objects that exist once per account (per user for the profile). Destroy SHALL remove them from state and warn.

#### Scenario: Auto recharge
- **WHEN** `telnyx_auto_recharge_preferences` sets `enabled = true` and a threshold and recharge amount
- **THEN** `PATCH /payment/auto_recharge_prefs` is sent and the next plan is empty

### Requirement: Spend limits
The provider SHALL manage `telnyx_spend_limit` per product and period, with exactly one of `amount` and `unlimited = true` sent on every create and update. Destroy SHALL remove the limit with `DELETE /spend_limits/{product}?period=<period>`, with the configured `reason`. A limit changed outside Terraform SHALL show as a change. An entry without a limit SHALL read as gone. Limits of single API keys are not managed.

#### Scenario: Change the reason only
- **WHEN** only `reason` of a limit with `amount = 50` changes
- **THEN** `PATCH /spend_limits/{product}?period=<period>` carries `amount` 50 and the reason

#### Scenario: Limit removed outside Terraform
- **WHEN** the list returns the product and period with `limit: null`
- **THEN** the next plan creates the limit again

### Requirement: Managed accounts
The provider SHALL manage `telnyx_managed_account`, with its global channel limit set through `PATCH /managed_accounts/{id}/update_global_channel_limit`, and its API key, API token and password sensitive. Because the API cannot delete managed accounts, destroy SHALL remove it from state and warn. `telnyx_managed_account_enable` and `telnyx_managed_account_disable` SHALL be actions.

#### Scenario: Destroy
- **WHEN** a managed account is destroyed
- **THEN** no request is sent and a warning says it still exists in Telnyx

### Requirement: Enterprises and Branded Calling
The provider SHALL manage `telnyx_enterprise`, `telnyx_display_identity_record` (created under an enterprise, imported as `<enterprise_id>/<id>`) and `telnyx_display_identity_record_phone_number` (one number per resource, added and removed through the DIR's batch operations). A DIR's call reasons SHALL be strings. The DIR workflow (submit, references, email verification, infringement update) and branded calling activation SHALL be actions.

#### Scenario: Call reasons
- **WHEN** a DIR is created with `call_reasons = ["Appointment reminders"]` and the API returns `[{"reason": "Appointment reminders", "created_at": "..."}]`
- **THEN** the next plan is empty

#### Scenario: Remove a number
- **WHEN** a `telnyx_display_identity_record_phone_number` for `+13125550100` is destroyed
- **THEN** `DELETE /dir/{dir_id}/phone_numbers` is sent with `{"phone_numbers": ["+13125550100"]}`

### Requirement: Phone number reputation
The provider SHALL manage `telnyx_enterprise_reputation`, identified by its enterprise, with `check_frequency`, `webhook_url` and `loa_document_id` updated in place through their own update operations, and `telnyx_enterprise_reputation_number`, identified by its phone number. Refresh, remediation, ownership confirmation and external verification SHALL be actions; their results are read with data sources.

#### Scenario: Change the frequency
- **WHEN** only `check_frequency` changes
- **THEN** only `PATCH /enterprises/{enterprise_id}/reputation/frequency` is sent

### Requirement: IAM roles and grants
The provider SHALL manage `telnyx_iam_role`, `telnyx_iam_role_statement`, `telnyx_iam_grant`, `telnyx_iam_guardrail_statement` and `telnyx_iam_api_key_scope`, and list each of them. Statements, grants and API key scopes SHALL be read from their list, because the API has no single-object read, and their `actions` SHALL be sets. A grant SHALL be replaced when it changes, because the API cannot update one.

#### Scenario: Statement of a role
- **WHEN** `telnyx_iam_role_statement` is created with `role_id = "r1"` and `actions = ["number_order.*"]`
- **THEN** the provider sends `POST /iam/roles/r1/statements` and reads the statement back from `GET /iam/roles/r1/statements`

#### Scenario: Grant changes
- **WHEN** `principal_id` of a `telnyx_iam_grant` changes
- **THEN** the plan replaces the grant

### Requirement: IAM lookups and actions
The provider SHALL offer `telnyx_iam_action`, `telnyx_iam_actions` and `telnyx_iam_api_keys` as data sources, and actions to delete the guardrail, delete an API key, and activate or deactivate an API key.

#### Scenario: Deactivate an API key
- **WHEN** `action "telnyx_iam_api_key_deactivate" "k" { config { api_key_id = "k1" } }` is invoked
- **THEN** the provider sends `POST /iam/api_keys/k1/actions/deactivate` once

### Requirement: IAM service accounts
The provider SHALL manage `telnyx_iam_service_account`, `telnyx_iam_service_account_token` and `telnyx_iam_service_account_federated_credential`, and list them. A token's `token` value SHALL be sensitive and kept in state from the create response, since later reads do not return it. A federated credential SHALL be replaced when it changes. Actions SHALL enable and disable a service account and activate and deactivate a token.

#### Scenario: Token value
- **WHEN** a `telnyx_iam_service_account_token` is created and refreshed
- **THEN** `token` holds the value from the create response, marked sensitive

### Requirement: IAM settings
The provider SHALL manage `telnyx_iam_settings`, one per organization, with `GET /iam/settings` and `PATCH /iam/settings`. Destroy SHALL remove it from state only. An action SHALL apply an IAM template with `POST /iam/settings/actions/apply_template`.

#### Scenario: Destroy IAM settings
- **WHEN** `telnyx_iam_settings` is destroyed
- **THEN** no request is sent and it leaves state with a warning

### Requirement: IAM runtime operations out of scope
Access logs (`GET /iam/access_logs`), policy explanation (`POST /iam/explain`) and simulation (`POST /iam/simulate`) SHALL be `out_of_scope`: they diagnose requests and configure nothing.

#### Scenario: Simulate stays out of scope
- **WHEN** coverage is checked
- **THEN** `POST /iam/simulate` is `out_of_scope` with a note
