locals {
  apps = toset(["meshcentral", "node-exporter", "smartctl-exporter", "traefik"])
}
