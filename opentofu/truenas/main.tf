resource "truenas_app" "this" {
  for_each = local.apps

  name                         = each.key
  custom_app                   = true
  custom_compose_config_string = file("${path.module}/../../docker/truenas/${each.key}/compose.yaml")
  running                      = true
}

moved {
  from = truenas_app.meshcentral
  to   = truenas_app.this["meshcentral"]
}

moved {
  from = truenas_app.node_exporter
  to   = truenas_app.this["node-exporter"]
}

moved {
  from = truenas_app.smartctl_exporter
  to   = truenas_app.this["smartctl-exporter"]
}

moved {
  from = truenas_app.traefik
  to   = truenas_app.this["traefik"]
}
