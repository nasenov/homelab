provider "bitwarden-secrets" {
  api_url         = "https://vault.bitwarden.eu/api"
  identity_url    = "https://vault.bitwarden.eu/identity"
  organization_id = "02c405b4-b45f-465e-8b17-b43000f00874"
}

data "bitwarden-secrets_secret" "truenas_api_key" {
  id = "049e60aa-41eb-4377-b5b7-b5220109b852"
}

provider "truenas" {
  endpoint = "wss://truenas.nasenov.dev/api/current"
  username = "nasenov"
  api_key  = data.bitwarden-secrets_secret.truenas_api_key.value
}
