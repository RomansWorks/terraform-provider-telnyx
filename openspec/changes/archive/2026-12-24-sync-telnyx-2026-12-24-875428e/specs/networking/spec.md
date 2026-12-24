## MODIFIED Requirements

### Requirement: Default gateway of a network
The provider SHALL manage `telnyx_network_default_gateway`, one per network, identified and imported by `network_id`. It SHALL be read from `GET /networks/{id}/default_gateway`, which returns the gateway as one object, a change of `wireguard_peer_id` SHALL replace it, and a data source of the same name SHALL read it.

#### Scenario: Import the default gateway
- **WHEN** `terraform import telnyx_network_default_gateway.x net1` runs
- **THEN** the gateway of network `net1` is read and a matching configuration has an empty plan


## ADDED Requirements

### Requirement: DNS servers
The provider SHALL manage `telnyx_dns_server` with `POST /dns_servers`, `GET /dns_servers/{id}`, `PATCH /dns_servers/{id}` and `DELETE /dns_servers/{id}`, and list DNS servers. A change of `network_id` or `region_code` SHALL replace the server.

#### Scenario: Move a DNS server
- **WHEN** `region_code` of a `telnyx_dns_server` changes
- **THEN** the plan replaces the server
