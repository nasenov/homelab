resource "unifi_device" "cloud_gateway_ultra" {
  site              = unifi_site.default.name
  mac               = "74:fa:29:54:ad:9b"
  name              = "Cloud Gateway Ultra"
  forget_on_destroy = false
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
