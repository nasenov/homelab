output "s3_buckets" {
  value = {
    for key in local.s3_buckets : key => {
      bsm_access_key_id        = bitwarden-secrets_secret.access_key[key].id
      bsm_access_key_secret_id = bitwarden-secrets_secret.access_key_secret[key].id
    }
  }
}
