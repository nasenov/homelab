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

resource "bitwarden-secrets_secret" "cloudflared_token" {
  key        = "CLOUDFLARE_TUNNEL_SECRET"
  value      = data.cloudflare_zero_trust_tunnel_cloudflared_token.homelab.token
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/cloudflare)"
}

output "cloudflared_token" {
  value = bitwarden-secrets_secret.cloudflared_token.id
}
