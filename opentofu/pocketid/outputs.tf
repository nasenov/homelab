output "clients" {
  value = {
    for key in keys(local.clients) : key => {
      client_id         = pocketid_client.this[key].id
      bsm_client_secret = try(bitwarden-secrets_secret.client_secret[key].id, null)
    }
  }
}
