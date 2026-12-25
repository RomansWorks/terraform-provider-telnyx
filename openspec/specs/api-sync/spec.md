# api-sync Specification

## Purpose
Keeps a pinned, verifiable copy of the Telnyx OpenAPI spec and derives the views and reports that agents use to keep the provider in step with the API.

## Requirements

### Requirement: Pinned upstream spec
The repository SHALL hold the Telnyx spec from `team-telnyx/openapi` (`openapi/spec3.json`) at `upstream/telnyx/spec3.json`, with `upstream/telnyx/lock.json` recording the repository, ref, commit and sha256. `make check` SHALL fail when the file does not match the lock.

#### Scenario: Hand edit detected
- **WHEN** someone edits the pinned spec without updating it through `make upstream-fetch`
- **THEN** `make check` fails and says to run `make upstream-fetch`

#### Scenario: Fetch with no upstream change
- **WHEN** `make upstream-fetch` runs and the upstream commit equals the lock's commit
- **THEN** no file changes

### Requirement: Agent-sized views
`make catalog` SHALL write one self-contained OpenAPI document per tag to `upstream/telnyx/by-tag/<tag-slug>.json`, holding only that tag's operations and the components they reference, and SHALL write `catalog/resources.yaml` listing candidate resources with their lifecycle operations and a schema hash. Output SHALL be deterministic.

#### Scenario: One product area
- **WHEN** an agent needs the Assistants API
- **THEN** it reads `upstream/telnyx/by-tag/assistants.json`, which resolves every reference it contains

#### Scenario: Re-running with no change
- **WHEN** `make catalog` runs twice on the same spec
- **THEN** the second run changes no file

### Requirement: Operation coverage
`catalog/coverage.yaml` SHALL have exactly one entry for every operation in the pinned spec, keyed by `METHOD /path`, with a bucket of `resource`, `data_source`, `action`, `ephemeral` or `out_of_scope`. `resource` and `ephemeral` entries SHALL name a Terraform type, and so SHALL reviewed `data_source` and `action` entries. `out_of_scope` entries SHALL give a reason and SHALL NOT name a type. `make check` SHALL fail on missing, stale or invalid entries.

#### Scenario: New upstream operation
- **WHEN** a sync adds an operation
- **THEN** `make catalog` adds an entry with a suggested bucket and `reviewed: false`, and leaves existing entries untouched

#### Scenario: Removed upstream operation
- **WHEN** a sync removes an operation
- **THEN** `make catalog` removes its entry and the API diff lists it

#### Scenario: Release readiness
- **WHEN** `apisync check -require-reviewed` runs while any entry has `reviewed: false`
- **THEN** it fails

#### Scenario: Out-of-scope entry with a name
- **WHEN** an `out_of_scope` entry names a Terraform type
- **THEN** `apisync check` reports it as invalid

#### Scenario: Reviewed entry without a name
- **WHEN** an entry with bucket `data_source` or `action` has `reviewed: true` and no `terraform` name
- **THEN** `apisync check` reports it as invalid

### Requirement: API diff report
`make api-diff` SHALL compare the spec at the previously pinned commit with the current pinned spec and write a Markdown report listing operations added, removed, changed and newly deprecated, and candidate resources added, removed and changed.

#### Scenario: Start of a sync change
- **WHEN** a sync change is created with the telnyx-sync schema
- **THEN** its first artifact is the generated `api-diff.md`

### Requirement: Scheduled upstream check
A scheduled workflow SHALL run at least daily, fetch the upstream spec, and when the commit changed, open or update one pull request containing the new pin, regenerated views, the API diff report, and the output of `make generate` (resource descriptors, docs and formatted examples). When `make generate` fails, the pull request SHALL still open, and its description SHALL say that generation failed.

#### Scenario: Upstream changed overnight
- **WHEN** Telnyx publishes a new spec commit
- **THEN** a pull request titled with the new commit appears with the diff report in its description

#### Scenario: Generated docs stay current
- **WHEN** the new spec changes an attribute description of an implemented resource
- **THEN** the sync pull request includes the regenerated descriptor and docs, so the `Generated docs` check passes

#### Scenario: Override names a removed operation
- **WHEN** `make generate` fails because an override uses an operation the new spec removed
- **THEN** the pull request opens with the pin and catalog, and its description says generation failed and must be fixed in the sync change

### Requirement: Aliased paths
When two operations share a method and operationId and their paths differ only by `/` versus `_` or a leading `/v2`, the review SHALL keep one canonical operation: the one with `x-latency-category`, then the one not under `/v2/`, then the one with fewer segments. The others SHALL be `out_of_scope` with the note `alias of <canonical key>`.

#### Scenario: Aliased path
- **WHEN** `GET /traffic_policy_profiles` and `GET /traffic/policy/profiles` share an operationId, and only `/traffic/policy/profiles` has `x-latency-category`
- **THEN** `GET /traffic_policy_profiles` is `out_of_scope` with the note `alias of GET /traffic/policy/profiles`, and only one `telnyx_traffic_policy_profile` exists

### Requirement: Canonical path removed upstream
When a sync removes the canonical operation of an aliased pair and an alias remains, the alias SHALL become canonical: it takes over the removed operation's coverage entry, overrides move to its path, and the Terraform type keeps its name, so users see no change.

#### Scenario: Canonical path removed upstream
- **WHEN** a sync removes `POST /oauth/clients` and keeps its alias `POST /oauth_clients`
- **THEN** `POST /oauth_clients` becomes `resource` / `telnyx_oauth_client`, the override creates with `POST /oauth_clients`, and existing state needs no change

### Requirement: Duplicate APIs
When two paths with different operationIds manage the same object, only one SHALL carry the resource. The other's operations SHALL be `out_of_scope` with the note `duplicate API of <type>`.

#### Scenario: Two RCS agent APIs
- **WHEN** `GET /rcs/agents/{id}` and `GET /messaging/rcs/agents/{id}` both retrieve an RCS agent
- **THEN** `telnyx_rcs_agent` uses `/rcs/agents`, and the `/messaging/rcs/agents` operations are `out_of_scope` with the note `duplicate API of telnyx_rcs_agent`

### Requirement: Resource lifecycle entries
Operations that create, read, update or delete one configuration object SHALL be `resource` entries naming that object's type, even when the object has no item `GET`. The collection `GET` that lists those objects SHALL be a `data_source` with the plural name.

#### Scenario: Configuration object without an item read
- **WHEN** an object has `POST /integration_secrets` and `DELETE /integration_secrets/{id}` but no item `GET`
- **THEN** both are `resource` entries for `telnyx_integration_secret`, and `GET /integration_secrets` is the data source `telnyx_integration_secrets`

### Requirement: Runtime and reporting operations
Operations on runtime traffic and its data SHALL be `out_of_scope` with the reason as the note. Runtime traffic covers calls, conferences, messages, faxes, chats, model inference, live sessions, recordings, mailbox content, test and mission runs, and OAuth flows. Reports, usage, metrics, logs, events and downloads SHALL be `out_of_scope` with the note `reporting`.

#### Scenario: Runtime object with a create and delete
- **WHEN** a path such as `/faxes/{id}` has create, read and delete operations but describes traffic rather than configuration
- **THEN** its entries are `out_of_scope` with a runtime reason, not a resource

### Requirement: Updates through several endpoints
Settings the API changes through separate endpoints of one object SHALL be update operations of that object's resource, not actions. When the API offers both a full replacement and incremental changes, the resource SHALL use one, and the others SHALL be `out_of_scope` with the note `alternative update`.

#### Scenario: Setting on its own endpoint
- **WHEN** `POST /sim_card_groups/{id}/actions/set_wireless_blocklist` changes the blocklist of a SIM card group
- **THEN** it is a `resource` entry of `telnyx_sim_card_group`, so the blocklist is an attribute that a plan can drift-check

#### Scenario: Replace beside add and remove
- **WHEN** an inbox's sender filters have a replacing `PUT` and incremental `POST` and `DELETE`
- **THEN** `telnyx_email_inbox_sender_filters` uses the `PUT`, and the `POST` and `DELETE` are `alternative update`

### Requirement: Lookups and previews
Lookups of data outside the account (such as number lookup and customer service records), validations, and previews that compute a result without storing it SHALL be `out_of_scope`.

#### Scenario: Address validation
- **WHEN** the review reaches `POST /addresses/actions/validate`
- **THEN** it is `out_of_scope` with the note `runtime: lookup`, not an action

### Requirement: Secrets, reads and one-shot operations
An operation that returns a secret value, such as a token, an activation code or a config containing keys, SHALL be `ephemeral` so the value never enters state. Any other `GET` SHALL be a `data_source`. Any other mutation, such as submitting, enabling, verifying, rotating or a bulk job, SHALL be an `action`.

#### Scenario: Token endpoint
- **WHEN** the review reaches `POST /telephony_credentials/{id}/token`
- **THEN** it is the ephemeral resource `telnyx_telephony_credential_token`, not an action or a data source
