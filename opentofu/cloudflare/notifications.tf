locals {
  notifications = {
    r2_storage = {
      name       = "R2 Storage"
      alert_type = "billing_usage_alert"

      filters = {
        product = ["r2_storage"]
        limit   = ["7516192768"] # 7 GB
      }
    }
    r2_class_a_operations = {
      name       = "R2 Class A"
      alert_type = "billing_usage_alert"

      filters = {
        product = ["r2_class_a_operations"]
        limit   = ["700000"]
      }
    }
    r2_class_b_operations = {
      name       = "R2 Class B"
      alert_type = "billing_usage_alert"

      filters = {
        product = ["r2_class_b_operations"]
        limit   = ["7000000"]
      }
    }
    cloudflare_tunnel_health = {
      name       = "Cloudflare Tunnel"
      alert_type = "tunnel_health_event"

      filters = {
        "new_status" : [
          "TUNNEL_STATUS_TYPE_DEGRADED",
          "TUNNEL_STATUS_TYPE_DOWN"
        ]
      }
    }
  }
}

data "bitwarden-secrets_secret" "email" {
  id = "78a7dea7-d7f9-46d6-a2aa-b52200f5e2f0"
}

resource "cloudflare_notification_policy" "this" {
  for_each = local.notifications

  account_id = data.bitwarden-secrets_secret.cloudflare_account_id.value
  name       = each.value.name
  alert_type = each.value.alert_type
  filters    = each.value.filters

  mechanisms = {
    email = [{
      "id" : data.bitwarden-secrets_secret.email.value
    }]
  }
}
