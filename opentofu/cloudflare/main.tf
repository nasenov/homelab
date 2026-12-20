data "bitwarden-secrets_secret" "cloudflare_account_id" {
  id = "55825328-d497-4da2-8014-b52200f4df6a"
}

data "cloudflare_account_api_token_permission_groups_list" "permission_groups" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
}

resource "cloudflare_zone" "nasenov_dev" {
  account = {
    id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  }
  name = "nasenov.dev"
  type = "full"
}

resource "cloudflare_zone_dnssec" "nasenov_dev" {
  zone_id = cloudflare_zone.nasenov_dev.id
  status  = "active"
}

resource "cloudflare_zone_setting" "ssl" {
  zone_id    = cloudflare_zone.nasenov_dev.id
  setting_id = "ssl"
  value      = "strict"
}

resource "cloudflare_zone_setting" "always_use_https" {
  zone_id    = cloudflare_zone.nasenov_dev.id
  setting_id = "always_use_https"
  value      = "on"
}

data "bitwarden-secrets_secret" "wan_public_ipv4" {
  id = "e95d0b39-7340-4bd7-9d5f-b5230105f843"
}

resource "cloudflare_dns_record" "cs_nasenov_dev" {
  zone_id = cloudflare_zone.nasenov_dev.id
  type    = "A"
  name    = "cs.nasenov.dev"
  content = sensitive(data.bitwarden-secrets_secret.wan_public_ipv4.value)
  proxied = false
  ttl     = 1
}
