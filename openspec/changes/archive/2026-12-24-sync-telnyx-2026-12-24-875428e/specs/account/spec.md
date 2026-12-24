## ADDED Requirements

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
