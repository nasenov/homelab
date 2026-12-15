variable "encryption_passphrase" {
  type      = string
  sensitive = true
}

variable "bws_access_token" {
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

variable "truenas_r2" {
  type = object({
    endpoint            = string
    access_key_id       = string
    secret_access_key   = string
    encryption_password = string
    encryption_salt     = string
  })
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
