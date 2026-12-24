# speech Specification

## Purpose
How the provider manages voice clones, voice designs and pronunciation dictionaries for Telnyx text-to-speech.

## Requirements

### Requirement: Voice clones
The provider SHALL manage `telnyx_voice_clone`, made from a voice design (`voice_design_id`, sent with `POST /voice_clones`) or from a recording (`audio_path`, uploaded with `POST /voice_clones/from_upload` as a multipart form with the other create arguments). Exactly one of the two SHALL be set. The recording's SHA-256 SHALL be tracked in `audio_sha256`: different content SHALL replace the clone, and a moved file with the same content SHALL not. A clone SHALL be read from the clone list.

#### Scenario: From a design
- **WHEN** a clone sets `voice_design_id`
- **THEN** the provider sends JSON to `POST /voice_clones` and the next plan is empty

#### Scenario: From a recording
- **WHEN** a clone sets `audio_path` to a WAV file
- **THEN** the provider uploads it with the clone's name, language and gender, and a new recording at the same path replaces the clone

#### Scenario: Rename
- **WHEN** `name` changes
- **THEN** the provider sends `PATCH /voice_clones/{id}`

### Requirement: Voice clone arguments
`provider` on `telnyx_voice_clone` SHALL be `voice_provider`, and the create request shapes of the different providers SHALL be merged into one set of arguments.

#### Scenario: Provider argument
- **WHEN** a clone sets `voice_provider = "telnyx"`
- **THEN** the create request carries `provider: "telnyx"`

### Requirement: Voice designs and pronunciation dictionaries
The provider SHALL manage `telnyx_voice_design` (`provider` as `voice_provider`; a design's text and prompt force replacement, and only its name is updated) with the `telnyx_voice_design_version_delete` action, and `telnyx_pronunciation_dictionary`, whose items are alias or phoneme entries told apart by `type`.

#### Scenario: Rename a design
- **WHEN** a design's `name` changes
- **THEN** the provider sends `PATCH /voice_designs/{id}` and the next plan is empty

### Requirement: Voice clone settings by source
`label`, `model_id` and `ref_text` describe a recording, so the plan SHALL reject them on a clone made from a voice design. Every update SHALL send `name`, which the update request requires. When the recording at `audio_path` is missing for an existing clone, the plan SHALL keep the stored `audio_sha256` and warn instead of failing.

#### Scenario: Gender change
- **WHEN** only `gender` changes on a clone named "Narrator"
- **THEN** the provider sends `PATCH /voice_clones/{id}` with `{"gender":"male","name":"Narrator"}`

#### Scenario: Label on a designed clone
- **WHEN** a clone sets both `voice_design_id` and `label`
- **THEN** the plan fails naming `label`

### Requirement: Community speech-to-text engines
The provider SHALL manage `telnyx_stt_integration` with `POST /stt_integrations`, `GET /stt_integrations/{id}`, `PATCH /stt_integrations/{id}` and `DELETE /stt_integrations/{id}`, list the account's engines, and list the engines it can use with `telnyx_stt_integrations_discoverable`. Actions SHALL enable and disable an engine. `PUT /stt_integrations/{id}` SHALL be `out_of_scope`, because PATCH updates the same fields.

#### Scenario: Update an engine
- **WHEN** `websocket_url` of a `telnyx_stt_integration` changes
- **THEN** the provider sends `PATCH /stt_integrations/{id}` with the new URL
