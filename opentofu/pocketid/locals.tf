locals {
  clients = {
    alertmanager = {
      name          = "Alertmanager"
      callback_urls = ["https://alertmanager.nasenov.dev/oauth2/callback"]
      launch_url    = "https://alertmanager.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus-light.svg"
    }
    victoria_logs = {
      name          = "VictoriaLogs"
      callback_urls = ["https://victoria-logs.nasenov.dev/oauth2/callback"]
      launch_url    = "https://victoria-logs.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victorialogs.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victorialogs-light.svg"
    }
  }
}
