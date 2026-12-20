locals {
  r2_account_tokens                      = toset(["rclone", "truenas-admin"])
  r2_buckets                             = toset(["obsidian", "truenas"])
  r2_bucket_write_permission_group       = one([for permission_group in data.cloudflare_account_api_token_permission_groups_list.permission_groups.result : permission_group if permission_group.name == "Workers R2 Storage Bucket Item Write"])
  r2_storage_write_permission_group      = one([for permission_group in data.cloudflare_account_api_token_permission_groups_list.permission_groups.result : permission_group if permission_group.name == "Workers R2 Storage Write"])
  r2_data_catalog_write_permission_group = one([for permission_group in data.cloudflare_account_api_token_permission_groups_list.permission_groups.result : permission_group if permission_group.name == "Workers R2 Data Catalog Write"])
  r2_sql_read_permission_group           = one([for permission_group in data.cloudflare_account_api_token_permission_groups_list.permission_groups.result : permission_group if permission_group.name == "Workers R2 SQL Read"])
}

resource "cloudflare_account_token" "r2" {
  for_each = local.r2_account_tokens

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.key
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.r2_storage_write_permission_group.id },
        { id = local.r2_data_catalog_write_permission_group.id },
        { id = local.r2_sql_read_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${data.bitwarden-secrets_secret.cloudflare_account_id.value}" : "*"
      })
    }
  ]
}

resource "cloudflare_r2_bucket" "this" {
  for_each = local.r2_buckets

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.key
  location   = "EEUR"

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_account_token" "r2_bucket_write" {
  for_each = local.r2_buckets

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = cloudflare_r2_bucket.this[each.key].name
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.r2_bucket_write_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.edge.r2.bucket.${data.bitwarden-secrets_secret.cloudflare_account_id.value}_${cloudflare_r2_bucket.this[each.key].jurisdiction}_${cloudflare_r2_bucket.this[each.key].name}" = "*"
      })
    }
  ]
}

resource "bitwarden-secrets_secret" "r2_access_key_secret" {
  for_each = merge(cloudflare_account_token.r2, cloudflare_account_token.r2_bucket_write)

  key        = "${upper(replace(each.key, "-", "_"))}_R2_ACCESS_KEY_SECRET"
  value      = sha256(each.value.value)
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/cloudflare)"
}

output "r2_account_tokens" {
  value = { for key, token in merge(cloudflare_account_token.r2, cloudflare_account_token.r2_bucket_write) :
    key => {
      access_key               = token.id
      bsm_access_key_secret_id = bitwarden-secrets_secret.r2_access_key_secret[key].id
    }
  }
}
