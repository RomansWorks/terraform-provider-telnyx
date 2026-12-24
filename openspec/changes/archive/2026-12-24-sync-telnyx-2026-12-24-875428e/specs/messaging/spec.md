## MODIFIED Requirements

### Requirement: Notifications
The provider SHALL manage `telnyx_notification_channel`, `telnyx_notification_profile` and `telnyx_notification_setting`, list them, and read the notification events and event conditions. A notification channel SHALL be replaced when its configuration changes, because the API has no update for it.

#### Scenario: Setting without update
- **WHEN** a notification setting's configuration changes
- **THEN** the plan replaces it, because the API has no update


#### Scenario: Channel without update
- **WHEN** a notification channel's `channel_destination` changes
- **THEN** the plan replaces the channel
