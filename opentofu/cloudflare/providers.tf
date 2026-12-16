provider "bitwarden-secrets" {
  api_url         = "https://vault.bitwarden.eu/api"
  identity_url    = "https://vault.bitwarden.eu/identity"
  organization_id = "02c405b4-b45f-465e-8b17-b43000f00874"
}

data "bitwarden-secrets_secret" "cloudflare_token" {
  id = "d375dad5-5b85-4e74-967d-b52200f38641"
}

provider "cloudflare" {
  api_token = data.bitwarden-secrets_secret.cloudflare_token.value
}
