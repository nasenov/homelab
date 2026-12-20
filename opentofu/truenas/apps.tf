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

resource "truenas_docker_config" "this" {
  pool                 = "tank"
  enable_image_updates = false
}

resource "truenas_catalog_config" "this" {
  preferred_trains = ["stable", "community"]
}

resource "truenas_app" "this" {
  for_each = toset([for f in fileset(path.module, "resources/apps/*/compose.yaml") : split("/", f)[2]])

  name                                    = each.key
  custom_app                              = true
  custom_compose_config_string            = file("${path.module}/resources/apps/${each.key}/compose.yaml")
  custom_compose_config_string_wo         = contains(keys(local.app_secret_overlays), each.key) ? jsonencode(local.app_secret_overlays[each.key].overlay) : null
  custom_compose_config_string_wo_version = contains(keys(local.app_secret_overlays), each.key) ? local.app_secret_overlays[each.key].version : null
  running                                 = true
}
