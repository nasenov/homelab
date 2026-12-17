resource "unifi_site" "default" {
  description = "Default"
}

resource "unifi_dns_record" "console" {
  name        = "unifi.nasenov.dev"
  record_type = "A"
  value       = "192.168.0.1"
  enabled     = true
}
