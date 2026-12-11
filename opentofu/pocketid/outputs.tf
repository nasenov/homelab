output "clients" {
  value = {
    for key in keys(local.clients) : key => {
      bsm_client_id     = bitwarden-secrets_secret.client_id[key].id
      bsm_client_secret = try(bitwarden-secrets_secret.client_secret[key].id, null)
    }
  }
}
