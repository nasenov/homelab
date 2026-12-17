resource "unifi_device" "cloud_gateway_ultra" {
  site              = unifi_site.default.name
  mac               = "74:fa:29:54:ad:9b"
  name              = "Cloud Gateway Ultra"
  forget_on_destroy = false
}

resource "unifi_device_port" "cloud_gateway_ultra_3" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.cloud_gateway_ultra.mac
  index                 = 3
  name                  = "Port 3"
  native_networkconf_id = unifi_network.trusted.id
  tagged_vlan_mgmt      = "block_all"
  forward               = "native"
  setting_preference    = "auto"
}

resource "unifi_device_port" "cloud_gateway_ultra_4" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.cloud_gateway_ultra.mac
  index                 = 4
  name                  = "Port 4"
  native_networkconf_id = unifi_network.guest.id
  tagged_vlan_mgmt      = "block_all"
  forward               = "native"
  setting_preference    = "auto"
}

resource "unifi_device" "usw_lite_8_poe" {
  site              = unifi_site.default.name
  mac               = "74:fa:29:7a:12:10"
  name              = "USW-Lite-8-PoE"
  forget_on_destroy = false

  config_network = {
    type    = "static"
    ip      = "192.168.0.2"
    netmask = "255.255.255.0"
    gateway = "192.168.0.1"
    dns1    = "192.168.0.1"
  }
}

resource "unifi_device_port" "usw_lite_8_poe_1" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.usw_lite_8_poe.mac
  index                 = 1
  name                  = "Port 1"
  native_networkconf_id = unifi_network.default.id
  tagged_vlan_mgmt      = "auto"
  forward               = "all"
  setting_preference    = "auto"
  poe_mode              = "auto"
  stp_edge_state        = "auto"
}

resource "unifi_device_port" "usw_lite_8_poe_2" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.usw_lite_8_poe.mac
  index                 = 2
  name                  = "Port 2"
  native_networkconf_id = unifi_network.iot.id
  tagged_vlan_mgmt      = "block_all"
  forward               = "native"
  setting_preference    = "manual"
  poe_mode              = "auto"
  stp_edge_state        = "enabled"
}

resource "unifi_device_port" "usw_lite_8_poe_3_4" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.usw_lite_8_poe.mac
  index                 = 3
  name                  = "Port 3"
  native_networkconf_id = unifi_network.servers.id
  tagged_vlan_mgmt      = "block_all"
  forward               = "native"
  setting_preference    = "manual"
  poe_mode              = "off"
  stp_edge_state        = "enabled"
  op_mode               = "aggregate"
  aggregate_members     = [3, 4]
}

resource "unifi_device_port" "usw_lite_8_port_5" {
  site                   = unifi_site.default.name
  device_mac             = unifi_device.usw_lite_8_poe.mac
  index                  = 5
  name                   = "Port 5"
  native_networkconf_id  = unifi_network.servers.id
  tagged_vlan_mgmt       = "custom"
  forward                = "customize"
  setting_preference     = "auto"
  stp_port_mode          = true
  stp_edge_state         = "enabled"
  stp_bpdu_guard_enabled = true

  tagged_networkconf_ids = [unifi_network.iot.id]
}

resource "unifi_device_port" "usw_lite_8_port_6" {
  site                   = unifi_site.default.name
  device_mac             = unifi_device.usw_lite_8_poe.mac
  index                  = 6
  name                   = "Port 6"
  native_networkconf_id  = unifi_network.servers.id
  tagged_vlan_mgmt       = "custom"
  forward                = "customize"
  setting_preference     = "auto"
  stp_port_mode          = true
  stp_edge_state         = "enabled"
  stp_bpdu_guard_enabled = true

  tagged_networkconf_ids = [unifi_network.iot.id]
}

resource "unifi_device_port" "usw_lite_8_port_7" {
  site                   = unifi_site.default.name
  device_mac             = unifi_device.usw_lite_8_poe.mac
  index                  = 7
  name                   = "Port 7"
  native_networkconf_id  = unifi_network.servers.id
  tagged_vlan_mgmt       = "custom"
  forward                = "customize"
  setting_preference     = "auto"
  stp_port_mode          = true
  stp_edge_state         = "enabled"
  stp_bpdu_guard_enabled = true

  tagged_networkconf_ids = [unifi_network.iot.id]
}

resource "unifi_device_port" "usw_lite_8_port_8" {
  site                  = unifi_site.default.name
  device_mac            = unifi_device.usw_lite_8_poe.mac
  index                 = 8
  name                  = "Port 8"
  native_networkconf_id = unifi_network.default.id
  tagged_vlan_mgmt      = "auto"
  forward               = "all"
  setting_preference    = "auto"
  stp_edge_state        = "disabled"
}

resource "unifi_device" "u7_lite" {
  site              = unifi_site.default.name
  mac               = "74:f9:2c:b6:c1:c8"
  name              = "U7 Lite"
  forget_on_destroy = false

  led = {
    override = "off"
  }

  config_network = {
    type    = "static"
    ip      = "192.168.0.3"
    netmask = "255.255.255.0"
    gateway = "192.168.0.1"
    dns1    = "192.168.0.1"
  }

  radio_table = [
    {
      radio = "ng"
      ht    = 20
    },
    {
      radio = "na"
      ht    = 80
    },
  ]
}
