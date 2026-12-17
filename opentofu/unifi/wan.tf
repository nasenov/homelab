data "bitwarden-secrets_secret" "wan_public_ipv4" {
  id = "e95d0b39-7340-4bd7-9d5f-b5230105f843"
}

data "bitwarden-secrets_secret" "wan_gateway_ipv4" {
  id = "a64f84ef-b1d2-4add-b7d8-b523010716e5"
}

resource "unifi_wan" "a1_bulgaria" {
  site                 = unifi_site.default.name
  name                 = "A1 Bulgaria"
  networkgroup         = "WAN"
  type                 = "static"
  mac_override_enabled = true

  provider_capabilities = {
    download_kilobits_per_second = 100000
    upload_kilobits_per_second   = 70000
  }

  static = {
    ip      = sensitive(data.bitwarden-secrets_secret.wan_public_ipv4.value)
    gateway = sensitive(data.bitwarden-secrets_secret.wan_gateway_ipv4.value)
    netmask = "255.255.255.192"
  }

  dns = {
    preference = "manual"
    primary    = "1.1.1.1"
    secondary  = "1.0.0.1"
  }
}
