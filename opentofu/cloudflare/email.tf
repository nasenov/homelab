resource "cloudflare_email_routing_dns" "nasenov_dev" {
  zone_id = cloudflare_zone.nasenov_dev.id
}

resource "cloudflare_email_routing_settings" "nasenov_dev" {
  depends_on = [cloudflare_email_routing_dns.nasenov_dev]

  zone_id            = cloudflare_zone.nasenov_dev.id
  support_subaddress = true
}

resource "cloudflare_email_routing_address" "personal" {
  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  email      = sensitive(data.bitwarden-secrets_secret.email.value)
}

resource "cloudflare_email_routing_rule" "admin" {
  zone_id = cloudflare_zone.nasenov_dev.id
  name    = "Forward admin@nasenov.dev to personal inbox"
  enabled = true

  matchers = [{
    type  = "literal"
    field = "to"
    value = "admin@nasenov.dev"
  }]

  actions = [{
    type  = "forward"
    value = [cloudflare_email_routing_address.personal.email]
  }]
}

resource "cloudflare_dns_record" "smtp2go_return_path" {
  zone_id = cloudflare_zone.nasenov_dev.id
  type    = "CNAME"
  name    = "em1414505.nasenov.dev"
  content = "return.smtp2go.net"
  proxied = false
  ttl     = 3600
}

resource "cloudflare_dns_record" "smtp2go_dkim" {
  zone_id = cloudflare_zone.nasenov_dev.id
  type    = "CNAME"
  name    = "s1414505._domainkey.nasenov.dev"
  content = "dkim.smtp2go.net"
  proxied = false
  ttl     = 14400
}

resource "cloudflare_dns_record" "smtp2go_tracking" {
  zone_id = cloudflare_zone.nasenov_dev.id
  type    = "CNAME"
  name    = "link.nasenov.dev"
  content = "track.smtp2go.net"
  proxied = false
  ttl     = 3600
}