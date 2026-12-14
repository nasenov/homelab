resource "truenas_docker_config" "this" {
  pool                 = "tank"
  enable_image_updates = false
}

resource "truenas_catalog_config" "this" {
  preferred_trains = ["stable", "community"]
}

resource "truenas_app" "this" {
  for_each = local.apps

  name                                    = each.key
  custom_app                              = true
  custom_compose_config_string            = file("${path.module}/../../docker/truenas/${each.key}/compose.yaml")
  custom_compose_config_string_wo         = contains(keys(local.app_secret_overlays), each.key) ? jsonencode(local.app_secret_overlays[each.key].overlay) : null
  custom_compose_config_string_wo_version = contains(keys(local.app_secret_overlays), each.key) ? local.app_secret_overlays[each.key].version : null
  running                                 = true
}

resource "truenas_group" "k8s" {
  name = "k8s"
  gid  = 1000
}

resource "truenas_user" "k8s" {
  username          = "k8s"
  full_name         = "kubernetes"
  uid               = 1000
  group             = truenas_group.k8s.id
  home              = "/var/empty"
  shell             = "/usr/sbin/nologin"
  password_disabled = true
}

resource "truenas_alert_service" "discord" {
  name    = "Discord"
  level   = "INFO"
  enabled = true

  # Discord's Slack-compatible webhook endpoint; TrueNAS has no native Discord type.
  attributes = jsonencode({
    type = "Slack"
  })
  attributes_secrets_wo         = jsonencode({ url = var.discord_alert_webhook_url })
  attributes_secrets_wo_version = 1
}
