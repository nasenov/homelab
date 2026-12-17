resource "unifi_vpn_server" "wireguard" {
  site   = unifi_site.default.name
  name   = "WireGuard"
  subnet = "192.168.10.1/24"

  wireguard = {
    port = 51821
  }
}

resource "unifi_wireguard_peer" "laptop" {
  site         = unifi_site.default.name
  network_id   = unifi_vpn_server.wireguard.id
  name         = "laptop"
  interface_ip = "192.168.10.2"
  public_key   = "pqSDcqRkknFlvzUtjsJ0V9b9aTprTuZd8G4vmVvVQFM="
}

resource "unifi_wireguard_peer" "phone" {
  site         = unifi_site.default.name
  network_id   = unifi_vpn_server.wireguard.id
  name         = "phone"
  interface_ip = "192.168.10.3"
  public_key   = "MiGkBiBYjsR7U+/YJjvZNY8TafVEe7eAHqYUqOlCfn8="
}
