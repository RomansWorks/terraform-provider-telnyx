## ADDED Requirements

### Requirement: SIPREC connector without update
A `telnyx_siprec_connector` SHALL be replaced when its configuration changes, because the API has no update for it.

#### Scenario: SIPREC connector without update
- **WHEN** a SIPREC connector's `host` changes
- **THEN** the plan replaces the connector
