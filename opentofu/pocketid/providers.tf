provider "bitwarden-secrets" {
  api_url         = "https://vault.bitwarden.eu/api"
  identity_url    = "https://vault.bitwarden.eu/identity"
  organization_id = "02c405b4-b45f-465e-8b17-b43000f00874"
}

data "bitwarden-secrets_secret" "pocketid_api_token" {
  id = "75f4907f-9ea1-48f8-a82d-b5220107d916"
}

provider "pocketid" {
  base_url  = "https://id.nasenov.dev"
  api_token = data.bitwarden-secrets_secret.pocketid_api_token.value
}
