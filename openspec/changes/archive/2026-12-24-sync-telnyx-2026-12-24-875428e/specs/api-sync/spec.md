## MODIFIED Requirements

### Requirement: Aliased paths
When two operations share a method and operationId and their paths differ only by `/` versus `_` or a leading `/v2`, the review SHALL keep one canonical operation: the one with `x-latency-category`, then the one not under `/v2/`, then the one with fewer segments. The others SHALL be `out_of_scope` with the note `alias of <canonical key>`.

#### Scenario: Aliased path
- **WHEN** `GET /traffic_policy_profiles` and `GET /traffic/policy/profiles` share an operationId, and only `/traffic/policy/profiles` has `x-latency-category`
- **THEN** `GET /traffic_policy_profiles` is `out_of_scope` with the note `alias of GET /traffic/policy/profiles`, and only one `telnyx_traffic_policy_profile` exists

## ADDED Requirements

### Requirement: Canonical path removed upstream
When a sync removes the canonical operation of an aliased pair and an alias remains, the alias SHALL become canonical: it takes over the removed operation's coverage entry, overrides move to its path, and the Terraform type keeps its name, so users see no change.

#### Scenario: Canonical path removed upstream
- **WHEN** a sync removes `POST /oauth/clients` and keeps its alias `POST /oauth_clients`
- **THEN** `POST /oauth_clients` becomes `resource` / `telnyx_oauth_client`, the override creates with `POST /oauth_clients`, and existing state needs no change
