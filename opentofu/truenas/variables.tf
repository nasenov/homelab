variable "encryption_passphrase" {
  type      = string
  sensitive = true
}

variable "truenas_api_key" {
  type      = string
  sensitive = true
}

variable "truenas_cloudflare_dns_api_token" {
  type      = string
  sensitive = true
}

variable "traefik_cloudflare_dns_api_token" {
  type      = string
  sensitive = true
}

variable "discord_alert_webhook_url" {
  type      = string
  sensitive = true
}
