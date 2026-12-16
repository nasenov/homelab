locals {
  s3_owner       = "nasenov"
  s3_buckets     = toset(["postgres", "sure", "volsync"])
  s3_access_keys = setunion(local.s3_buckets, toset(["rclone"]))
}

data "bitwarden-secrets_secret" "traefik_cloudflare_dns_api_token" {
  id = "26f4f565-af59-4060-92eb-3a6a8e7469db"
}

locals {
  app_secret_overlays = {
    traefik = {
      version = 1
      overlay = {
        services = {
          traefik = {
            environment = {
              CLOUDFLARE_DNS_API_TOKEN = data.bitwarden-secrets_secret.traefik_cloudflare_dns_api_token.value
            }
          }
        }
      }
    }
  }
}
