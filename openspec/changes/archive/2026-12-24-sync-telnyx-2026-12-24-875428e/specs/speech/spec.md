## ADDED Requirements

### Requirement: Community speech-to-text engines
The provider SHALL manage `telnyx_stt_integration` with `POST /stt_integrations`, `GET /stt_integrations/{id}`, `PATCH /stt_integrations/{id}` and `DELETE /stt_integrations/{id}`, list the account's engines, and list the engines it can use with `telnyx_stt_integrations_discoverable`. Actions SHALL enable and disable an engine. `PUT /stt_integrations/{id}` SHALL be `out_of_scope`, because PATCH updates the same fields.

#### Scenario: Update an engine
- **WHEN** `websocket_url` of a `telnyx_stt_integration` changes
- **THEN** the provider sends `PATCH /stt_integrations/{id}` with the new URL
