locals {
  clients = {
    alertmanager = {
      name          = "Alertmanager"
      callback_urls = ["https://alertmanager.nasenov.dev/oauth2/callback"]
      launch_url    = "https://alertmanager.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus-light.svg"
    }
    hubble = {
      name          = "Hubble"
      callback_urls = ["https://hubble.nasenov.dev/oauth2/callback"]
      launch_url    = "https://hubble.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/cilium.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/cilium-light.svg"
    }
    victoria_logs = {
      name          = "VictoriaLogs"
      callback_urls = ["https://victoria-logs.nasenov.dev/oauth2/callback"]
      launch_url    = "https://victoria-logs.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victorialogs.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victorialogs-light.svg"
    }
    victoria_metrics = {
      name          = "VictoriaMetrics"
      callback_urls = ["https://victoria-metrics.nasenov.dev/oauth2/callback"]
      launch_url    = "https://victoria-metrics.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victoriametrics.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/victoriametrics-light.svg"
    }
  }
}
