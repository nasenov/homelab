resource "truenas_app" "this" {
  for_each = local.apps

  name                         = each.key
  custom_app                   = true
  custom_compose_config_string = file("${path.module}/../../docker/truenas/${each.key}/compose.yaml")
  running                      = true
}
