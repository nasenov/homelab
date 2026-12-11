provider "pocketid" {
  base_url  = "https://id.nasenov.dev"
  api_token = var.pocketid_api_token
}

provider "bitwarden-secrets" {
  api_url         = "https://vault.bitwarden.eu/api"
  identity_url    = "https://vault.bitwarden.eu/identity"
  access_token    = var.bws_access_token
  organization_id = "02c405b4-b45f-465e-8b17-b43000f00874"
}
