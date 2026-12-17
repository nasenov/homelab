resource "unifi_firewall_zone" "internal" {
  site        = unifi_site.default.name
  name        = "Internal"
  network_ids = [unifi_network.default.id, unifi_network.trusted.id]
}

resource "unifi_firewall_zone" "external" {
  site        = unifi_site.default.name
  name        = "External"
  network_ids = [unifi_wan.a1_bulgaria.id, "6ac2df875bdb726f6ad82e95"]
}

resource "unifi_firewall_zone" "gateway" {
  site        = unifi_site.default.name
  name        = "Gateway"
  network_ids = []
}

resource "unifi_firewall_zone" "vpn" {
  site        = unifi_site.default.name
  name        = "Vpn"
  network_ids = [unifi_vpn_server.wireguard.id]
}

resource "unifi_firewall_zone" "hotspot" {
  site        = unifi_site.default.name
  name        = "Hotspot"
  network_ids = [unifi_network.guest.id]
}

resource "unifi_firewall_zone" "dmz" {
  site        = unifi_site.default.name
  name        = "Dmz"
  network_ids = [unifi_network.servers.id, unifi_network.services.id]
}

resource "unifi_firewall_zone" "iot" {
  site        = unifi_site.default.name
  name        = "IoT"
  network_ids = [unifi_network.iot.id]
}

resource "unifi_firewall_policy" "allow_dmz_to_dmz" {
  site                  = unifi_site.default.name
  name                  = "Allow DMZ -> DMZ"
  action                = "ALLOW"
  connection_state_type = "ALL"
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "all"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.dmz.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.dmz.id
  }
}

resource "unifi_firewall_policy" "allow_bgp" {
  site                  = unifi_site.default.name
  name                  = "Allow BGP"
  action                = "ALLOW"
  connection_state_type = "ALL"
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "tcp"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.dmz.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    port               = "179"
    zone_id            = unifi_firewall_zone.gateway.id
  }
}

resource "unifi_firewall_policy" "allow_ntp" {
  site                  = unifi_site.default.name
  name                  = "Allow NTP"
  action                = "ALLOW"
  connection_state_type = "ALL"
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "udp"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.dmz.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    port               = "123"
    zone_id            = unifi_firewall_zone.gateway.id
  }
}

resource "unifi_firewall_policy" "allow_vpn_to_iot" {
  site                  = unifi_site.default.name
  name                  = "Allow VPN -> IoT"
  action                = "ALLOW"
  connection_state_type = "ALL"
  create_allow_respond  = true
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "all"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.vpn.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.iot.id
  }
}

resource "unifi_firewall_policy" "allow_https" {
  site                  = unifi_site.default.name
  name                  = "Allow HTTPS"
  action                = "ALLOW"
  connection_state_type = "ALL"
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "tcp"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.dmz.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    port               = "443"
    zone_id            = unifi_firewall_zone.gateway.id
  }
}

resource "unifi_firewall_policy" "allow_internal_to_iot" {
  site                  = unifi_site.default.name
  name                  = "Allow Internal -> IoT"
  action                = "ALLOW"
  connection_state_type = "ALL"
  create_allow_respond  = true
  enabled               = true
  ip_version            = "BOTH"
  protocol              = "all"

  source = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.internal.id
  }

  destination = {
    matching_target    = "ANY"
    port_matching_type = "ANY"
    zone_id            = unifi_firewall_zone.iot.id
  }
}
