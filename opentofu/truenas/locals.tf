locals {
  s3_buckets = toset(["postgres", "sure", "volsync"])
  s3_owner   = "nasenov"

  # One access key per bucket, plus a dedicated key for rclone.
  s3_access_keys = setunion(local.s3_buckets, toset(["rclone"]))
}

locals {
  apps = toset(["meshcentral", "node-exporter", "smartctl-exporter", "traefik"])

  app_secret_overlays = {
    traefik = {
      version = 1
      overlay = {
        services = {
          traefik = {
            environment = {
              CLOUDFLARE_DNS_API_TOKEN = var.traefik_cloudflare_dns_api_token
            }
          }
        }
      }
    }
  }
}
