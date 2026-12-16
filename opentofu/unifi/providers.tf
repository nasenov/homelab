provider "bitwarden-secrets" {
  api_url         = "https://vault.bitwarden.eu/api"
  identity_url    = "https://vault.bitwarden.eu/identity"
  organization_id = "02c405b4-b45f-465e-8b17-b43000f00874"
}

data "bitwarden-secrets_secret" "unifi_api_key" {
  id = "25deab27-e62e-4891-8cfa-b52201171b87"
}

provider "unifi" {
  api_url = "https://unifi.nasenov.dev"
  api_key = data.bitwarden-secrets_secret.unifi_api_key.value
}
