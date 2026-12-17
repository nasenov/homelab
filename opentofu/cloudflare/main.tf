data "bitwarden-secrets_secret" "cloudflare_account_id" {
  id = "55825328-d497-4da2-8014-b52200f4df6a"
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

data "cloudflare_account_api_token_permission_groups_list" "permission_groups" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
}

resource "cloudflare_account_token" "dns_write" {
  for_each = local.dns_write_account_tokens

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.key
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.dns_write_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${cloudflare_zone.nasenov_dev.id}" = "*"
      })
    }
  ]
}

resource "cloudflare_r2_bucket" "this" {
  for_each = local.r2_buckets

  account_id    = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name          = each.key
  location      = "EEUR"
  storage_class = "Standard"

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_account_token" "r2_bucket_write" {
  for_each = local.r2_buckets

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = cloudflare_r2_bucket.this[each.key].name
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.r2_bucket_write_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.edge.r2.bucket.${data.bitwarden-secrets_secret.cloudflare_account_id.value}_${cloudflare_r2_bucket.this[each.key].jurisdiction}_${cloudflare_r2_bucket.this[each.key].name}" = "*"
      })
    }
  ]
}

resource "cloudflare_account_token" "rclone" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = "rclone"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.r2_bucket_write_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${data.bitwarden-secrets_secret.cloudflare_account_id.value}" : "*"
      })
    }
  ]
}

resource "cloudflare_account_token" "truenas_admin" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = "truenas-admin"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.r2_storage_write_permission_group.id },
        { id = local.r2_data_catalog_write_permission_group.id },
        { id = local.r2_sql_read_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${data.bitwarden-secrets_secret.cloudflare_account_id.value}" : "*"
      })
    }
  ]
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "homelab" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = "homelab"
  config_src = "cloudflare"
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "homelab" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "homelab" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
  source     = "cloudflare"
  config = {
    ingress = [
      {
        hostname = "*.nasenov.dev"
        origin_request = {
          http2_origin       = true
          origin_server_name = "external.nasenov.dev"
        }
        service = "https://envoy-external.networking.svc.cluster.local"
      },
      {
        service = "http_status:404"
      }
    ]
  }
}

resource "cloudflare_dns_record" "external_nasenov_dev" {
  zone_id = cloudflare_zone.nasenov_dev.id
  type    = "CNAME"
  name    = "external.nasenov.dev"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.homelab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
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

import {
  to = cloudflare_dns_record.cs_nasenov_dev
  id = "${cloudflare_zone.nasenov_dev.id}/338f34655796ac39cb75f604f2b50baf"
}

data "bitwarden-secrets_secret" "email" {
  id = "78a7dea7-d7f9-46d6-a2aa-b52200f5e2f0"
}

resource "cloudflare_notification_policy" "this" {
  for_each = local.cloudflare_notifications

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.value.name
  alert_type = each.value.alert_type
  filters    = each.value.filters

  mechanisms = {
    email = [{
      "id" : data.bitwarden-secrets_secret.email.value
    }]
  }
}
