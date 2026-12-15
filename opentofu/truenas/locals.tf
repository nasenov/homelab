locals {
  s3_buckets = toset(["postgres", "sure", "volsync"])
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
