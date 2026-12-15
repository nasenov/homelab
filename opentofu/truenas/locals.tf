locals {
  s3_buckets = toset(["postgres", "sure", "volsync"])

  # One access key per bucket, plus a dedicated key for rclone.
  s3_access_keys = merge(
    { for bucket in local.s3_buckets : bucket => truenas_s3_bucket.this[bucket].owner },
    { rclone = "nasenov" }
  )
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
