resource "unifi_dns_record" "console" {
  name        = "unifi.nasenov.dev"
  record_type = "A"
  value       = "192.168.0.1"
  enabled     = true
}

resource "unifi_dns_record" "truenas" {
  site        = unifi_site.default.name
  name        = "truenas.nasenov.dev"
  record_type = "A"
  value       = unifi_client.truenas.fixed_ip
  enabled     = true
}

resource "unifi_dns_record" "truenas_apps" {
  site        = unifi_site.default.name
  name        = "apps.truenas.nasenov.dev"
  record_type = "A"
  value       = "192.168.20.16"
  enabled     = true
}

resource "unifi_dns_record" "truenas_smartctl_exporter" {
  site        = unifi_site.default.name
  name        = "smartctl-exporter.truenas.nasenov.dev"
  record_type = "CNAME"
  value       = unifi_dns_record.truenas_apps.name
  enabled     = true
}

resource "unifi_dns_record" "truenas_node_exporter" {
  site        = unifi_site.default.name
  name        = "node-exporter.truenas.nasenov.dev"
  record_type = "CNAME"
  value       = unifi_dns_record.truenas_apps.name
  enabled     = true
}

resource "unifi_dns_record" "truenas_meshcentral" {
  site        = unifi_site.default.name
  name        = "meshcentral.truenas.nasenov.dev"
  record_type = "CNAME"
  value       = unifi_dns_record.truenas_apps.name
  enabled     = true
}
