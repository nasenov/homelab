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
