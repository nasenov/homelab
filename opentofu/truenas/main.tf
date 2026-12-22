resource "truenas_network_interface" "eno1" {
  name = "eno1"
  type = "PHYSICAL"
}

resource "truenas_network_interface" "enp2s0" {
  name = "enp2s0"
  type = "PHYSICAL"
}

resource "truenas_network_config" "this" {
  ipv4gateway = "192.168.20.1"
  nameserver1 = "192.168.20.1"
}

resource "truenas_network_interface" "bond0" {
  name             = "bond0"
  ipv4_dhcp        = false
  type             = "LINK_AGGREGATION"
  lag_protocol     = "LACP"
  xmit_hash_policy = "LAYER2+3"
  lacpdu_rate      = "FAST"
  lag_ports        = ["eno1", "enp2s0"]

  aliases = [{
    type    = "INET"
    address = "192.168.20.15"
    netmask = 24
  }]

  depends_on = [truenas_network_config.this]
}

data "bitwarden-secrets_secret" "truenas_cloudflare_dns_api_token" {
  id = "784e423e-8c05-40e0-9edb-2f1197e9faa1"
}

resource "truenas_acme_dns_authenticator" "cloudflare" {
  name                          = "cloudflare"
  attributes                    = jsonencode({ authenticator = "cloudflare" })
  attributes_secrets_wo         = jsonencode({ api_token = data.bitwarden-secrets_secret.truenas_cloudflare_dns_api_token.value })
  attributes_secrets_wo_version = 1
}

resource "truenas_certificate" "csr" {
  name             = "truenas-csr"
  create_type      = "CERTIFICATE_CREATE_CSR"
  key_type         = "EC"
  ec_curve         = "SECP384R1"
  common           = "truenas.nasenov.dev"
  san              = ["truenas.nasenov.dev"]
  digest_algorithm = "SHA384"
  store_privatekey = false
}

resource "truenas_certificate" "this" {
  name               = "truenas"
  create_type        = "CERTIFICATE_CREATE_ACME"
  csr_id             = truenas_certificate.csr.id
  acme_directory_uri = "https://acme-v02.api.letsencrypt.org/directory"
  tos                = true
  renew_days         = 10

  dns_mapping = {
    "DNS:truenas.nasenov.dev" = truenas_acme_dns_authenticator.cloudflare.id
  }
}

resource "truenas_system_general" "this" {
  timezone       = "Europe/Sofia"
  ui_certificate = truenas_certificate.this.id
}

data "bitwarden-secrets_secret" "discord_alert_webhook_url" {
  id = "ad73bbd1-4413-454f-9e61-b522010a878c"
}

resource "truenas_alert_service" "discord" {
  name    = "Discord"
  level   = "INFO"
  enabled = true

  attributes                    = jsonencode({ type = "Slack" })
  attributes_secrets_wo         = jsonencode({ url = data.bitwarden-secrets_secret.discord_alert_webhook_url.value })
  attributes_secrets_wo_version = 1
}

resource "truenas_pool" "tank" {
  name          = "tank"
  autotrim      = true
  checksum      = "ON"
  deduplication = "OFF"

  topology = {
    data = [{ type = "MIRROR", disks = ["S754NX0X911196W", "S754NX0X604886R"] }]
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_scrub_task" "tank_weekly" {
  pool      = truenas_pool.tank.id
  threshold = 35
  enabled   = true

  schedule = {
    minute = "00"
    hour   = "00"
    dom    = "*"
    month  = "*"
    dow    = "7" # Sunday
  }
}
