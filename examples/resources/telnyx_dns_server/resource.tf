resource "telnyx_dns_server" "office" {
  name        = "office-dns"
  network_id  = telnyx_network.office.id
  region_code = "ashburn-va"
  forwarders  = ["1.1.1.1", "8.8.8.8"]
}

resource "telnyx_network" "office" {
  name = "office"
}
