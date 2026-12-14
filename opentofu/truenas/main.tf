resource "truenas_app" "meshcentral" {
  name                          = "meshcentral"
  custom_app                    = true
  custom_compose_config_string  = file("${path.module}/../../docker/truenas/meshcentral/compose.yaml")
  running                       = true
}

resource "truenas_app" "node_exporter" {
  name                          = "node-exporter"
  custom_app                    = true
  custom_compose_config_string  = file("${path.module}/../../docker/truenas/node-exporter/compose.yaml")
  running                       = true
}

resource "truenas_app" "smartctl_exporter" {
  name                          = "smartctl-exporter"
  custom_app                    = true
  custom_compose_config_string  = file("${path.module}/../../docker/truenas/smartctl-exporter/compose.yaml")
  running                       = true
}

resource "truenas_app" "traefik" {
  name                          = "traefik"
  custom_app                    = true
  custom_compose_config_string  = file("${path.module}/../../docker/truenas/traefik/compose.yaml")
  running                       = true
}
