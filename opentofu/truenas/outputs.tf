output "s3_access_keys" {
  value = {
    for key in local.s3_access_keys : key => {
      access_key_id            = truenas_s3_access_key.this[key].access_key
      bsm_access_key_secret_id = bitwarden-secrets_secret.access_key_secret[key].id
    }
  }
}
