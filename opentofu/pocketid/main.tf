data "pocketid_group" "admins" {
  name = "admins"
}

resource "pocketid_client" "this" {
  for_each = local.clients

  name          = each.value.name
  callback_urls = each.value.callback_urls
  launch_url    = each.value.launch_url
  logo_url      = each.value.logo_url
  dark_logo_url = each.value.dark_logo_url

  is_public           = try(each.value.is_public, false)
  pkce_enabled        = try(each.value.pkce_enabled, true)
  allowed_user_groups = try(each.value.allowed_user_groups, [data.pocketid_group.admins.id])
}

resource "bitwarden-secrets_secret" "client_id" {
  for_each = local.clients

  key        = "${upper(each.key)}_OIDC_CLIENT_ID"
  value      = pocketid_client.this[each.key].id
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/pocketid)"
}

resource "bitwarden-secrets_secret" "client_secret" {
  for_each = { for key, client in pocketid_client.this : key => client if !client.is_public }

  key        = "${upper(each.key)}_OIDC_CLIENT_SECRET"
  value      = each.value.client_secret
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/pocketid)"
}
