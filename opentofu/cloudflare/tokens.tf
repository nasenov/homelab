locals {
  dns_write_account_tokens   = toset(["cert-manager", "external-dns", "traefik", "truenas", "unifi"])
  dns_write_permission_group = one([for permission_group in data.cloudflare_account_api_token_permission_groups_list.permission_groups.result : permission_group if permission_group.name == "DNS Write"])
}

resource "cloudflare_account_token" "dns_write" {
  for_each = local.dns_write_account_tokens

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.key
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.dns_write_permission_group.id }
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.${cloudflare_zone.nasenov_dev.id}" = "*"
      })
    }
  ]
}

resource "bitwarden-secrets_secret" "dns_write" {
  for_each = cloudflare_account_token.dns_write

  key        = "${upper(replace(each.key, "-", "_"))}_CLOUDFLARE_API_TOKEN"
  value      = each.value.value
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/cloudflare)"
}

output "dns_write_account_tokens" {
  value = { for key, secret in bitwarden-secrets_secret.dns_write : key => secret.id }
}
