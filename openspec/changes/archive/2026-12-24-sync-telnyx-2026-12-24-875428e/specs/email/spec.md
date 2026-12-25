## MODIFIED Requirements

### Requirement: Email lookups and actions
The provider SHALL offer a data source of the same name for each email resource that has a read, the lists of the email resources, `telnyx_email_domain_dns_records` and `telnyx_email_domain_health` as data sources, and `telnyx_email_domain_verify` as an action. The API no longer offers DKIM key rotation, so there is no rotate action.

#### Scenario: DNS records to publish
- **WHEN** `data "telnyx_email_domain_dns_records" "d" { domain_id = telnyx_email_domain.d.id }` is read
- **THEN** the provider sends `GET /email_domains/{domain_id}/dns_records` and lists the records
