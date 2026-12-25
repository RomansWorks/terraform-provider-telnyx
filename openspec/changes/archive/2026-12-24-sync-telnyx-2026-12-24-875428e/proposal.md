# Proposal

## Why

The daily sync pinned `team-telnyx/openapi@875428e` (branch `sync/telnyx-api`, PR #37). Upstream range: `bf2eb8e` to `875428e`. It adds 94 operations (IAM, AI sandboxes, DNS servers, community STT engines), removes 57 and changes 367. `make generate` failed on the sync branch because 18 overrides used removed operations.

## What Changes

- **Renamed paths**: most removed operations are the canonical side of an aliased pair whose alias stays (`/oauth/clients` → `/oauth_clients`, `/traffic/policy/profiles` → `/traffic_policy_profiles`, `/user/addresses` → `/user_addresses`, `/messaging/hosted/numbers` → `/messaging_hosted_numbers`, `/messaging_numbers/bulk_updates` → `/messaging_numbers_bulk_updates`, `/messaging/profiles/{id}/...` → `/messaging_profiles/{id}/...`, `/10dlc/brand_feedback/{brandId}` → `/10dlc/brand/feedback/{brandId}`, `.../osr_attributes` → `.../osr/attributes`, `/customer_service_records` → `/porting/customer_service_records`). Overrides move to the remaining path and the coverage entry moves with them. Terraform types and attributes do not change. `telnyx_oauth_client` now updates with `PATCH` (the `PUT` is gone).
- **Removed without replacement (pre-release, not deprecated)**: v0.1.0 was never tagged, so nothing released uses them. Removed: actions `telnyx_10dlc_brand_2fa_email`, `telnyx_email_domain_rotate_dkim`, `telnyx_requirement_version_schedule`, `telnyx_requirement_version_cancel`; update of `telnyx_notification_channel` and `telnyx_siprec_connector` (changes now replace them); attributes `telnyx_ai_assistant.voice_settings.speed` and `telnyx_phone_number.address_id` (gone from the request schemas). `telnyx_available_phone_numbers.filter_national_destination_code` becomes a list (the API takes several values).
- **Changed**: `telnyx_network_default_gateway` reads `GET /networks/{id}/default_gateway` directly (it now returns one object) and gains a data source. AI assistant `avatar_settings` keeps its object shape and gains `background_color` (codegen: constraint-only unions with `merge_variants`). Other changes add attributes, enum values and descriptions.
- **New, IAM**: resources `telnyx_iam_role`, `telnyx_iam_role_statement`, `telnyx_iam_grant`, `telnyx_iam_guardrail_statement`, `telnyx_iam_service_account`, `telnyx_iam_service_account_token`, `telnyx_iam_service_account_federated_credential`, `telnyx_iam_api_key_scope`, `telnyx_iam_settings`; their list data sources, `telnyx_iam_action(s)`, `telnyx_iam_api_keys`; 9 actions.
- **New, other**: `telnyx_dns_server`, `telnyx_stt_integration` (+ lists, `telnyx_stt_integrations_discoverable`, enable/disable actions).
- **Out of scope**: AI sandboxes (21 ops: short-lived compute sessions with execs, files, logs, stdin), conversation quality, audio watermark detection, usage report summary, meeting session data, IAM access logs, explain and simulate, `PUT /stt_integrations/{id}` (PATCH covers it).

## Deferred

- None. Every item in api-diff.md is implemented, moved, removed as above or classified in `catalog/coverage.yaml`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `account`: IAM.
- `networking`: DNS servers; default gateway read.
- `speech`: community STT engines.
- `email`, `messaging`, `voice`: removed DKIM rotation; notification channels and SIPREC connectors replace on change.
- `api-sync`: canonical path removed upstream.
- `codegen`: constraint-only unions under `merge_variants`, for actions and data sources too.

## Impact

- `generator/overrides/`: 25 added, 4 removed, 20 changed (13 for removed or moved operations, 7 to set `merge_variants`); `internal/codegen` (union rule, merge_variants scope) with a test.
- `catalog/coverage.yaml`: entries moved to remaining aliases, dangling alias notes cleaned, 94 new entries reviewed.
- `internal/provider/generated/`, `docs/` regenerated; 5 new examples; `.changes/0.1.0.md` and `CHANGELOG.md` lose the two removed actions; changelog: two features, one enhancement, one note.
