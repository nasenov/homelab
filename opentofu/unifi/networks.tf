resource "unifi_network" "default" {
  site   = unifi_site.default.name
  name   = "Default"
  subnet = "192.168.0.1/24"

  dhcp_server = {
    enabled = true
    start   = "192.168.0.100"
    stop    = "192.168.0.254"
  }
}

resource "unifi_network" "servers" {
  site   = unifi_site.default.name
  name   = "Servers"
  subnet = "192.168.20.1/24"
  vlan   = 2

  # TrueNAS and its app ingress use static addresses .15 and .16.
  dhcp_server = {
    enabled = true
    start   = "192.168.20.100"
    stop    = "192.168.20.254"
  }

  dhcp_guarding = {
    enabled = true
    servers = ["192.168.20.1"]
  }
}

resource "unifi_network" "iot" {
  site   = unifi_site.default.name
  name   = "IoT"
  subnet = "192.168.40.1/24"
  vlan   = 3

  dhcp_server = {
    enabled = true
    start   = "192.168.40.100"
    stop    = "192.168.40.254"
  }

  dhcp_guarding = {
    enabled = true
    servers = ["192.168.40.1"]
  }
}

resource "unifi_network" "services" {
  site   = unifi_site.default.name
  name   = "Services"
  subnet = "192.168.30.1/24"
  vlan   = 4
}

resource "unifi_network" "trusted" {
  setting_preference = "auto"
  site               = unifi_site.default.name
  name               = "Trusted"
  subnet             = "192.168.50.1/24"
  vlan               = 5

  dhcp_server = {
    enabled = true
    start   = "192.168.50.100"
    stop    = "192.168.50.254"
  }

  dhcp_guarding = {
    enabled = true
    servers = ["192.168.50.1"]
  }
}

resource "unifi_network" "guest" {
  setting_preference = "auto"
  site               = unifi_site.default.name
  name               = "Guest"
  subnet             = "192.168.60.1/24"
  vlan               = 6

  dhcp_server = {
    enabled = true
    start   = "192.168.60.100"
    stop    = "192.168.60.254"
  }

  dhcp_guarding = {
    enabled = true
    servers = ["192.168.60.1"]
  }
}
