data "unifi_client_qos_rate" "default" {
  site = unifi_site.default.name
  name = "Default"
}

data "bitwarden-secrets_secret" "tp_link_1228_passphrase" {
  id = "ded3cf2e-7228-4f4d-9236-b52301181555"
}

data "bitwarden-secrets_secret" "u7_lite_passphrase" {
  id = "d82d4d43-d667-4d14-8448-b523011846af"
}

resource "unifi_wlan" "tp_link_1228" {
  site                  = unifi_site.default.name
  name                  = "TP-Link_1228"
  network_id            = unifi_network.guest.id
  user_group_id         = data.unifi_client_qos_rate.default.id
  enabled               = true
  security              = "wpapsk"
  passphrase_wo         = data.bitwarden-secrets_secret.tp_link_1228_passphrase.value
  passphrase_wo_version = 1
  l2_isolation          = true

  wpa = {
    mode       = "wpa2"
    encryption = "ccmp"
  }
}

resource "unifi_wlan" "u7_lite" {
  site                  = unifi_site.default.name
  name                  = "UniFi-AP-U7-Lite"
  network_id            = unifi_network.trusted.id
  user_group_id         = data.unifi_client_qos_rate.default.id
  enabled               = true
  security              = "wpapsk"
  passphrase_wo         = data.bitwarden-secrets_secret.u7_lite_passphrase.value
  passphrase_wo_version = 1

  wpa = {
    mode       = "wpa2"
    encryption = "ccmp"
  }
}
