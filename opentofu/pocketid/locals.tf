locals {
  clients = {
    alertmanager = {
      name          = "Alertmanager"
      callback_urls = ["https://alertmanager.nasenov.dev/oauth2/callback"]
      launch_url    = "https://alertmanager.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/prometheus-light.svg"
    }
    audiobookshelf = {
      name = "Audiobookshelf"
      callback_urls = [
        "https://audiobookshelf.nasenov.dev/auth/openid/callback",
        "https://audiobookshelf.nasenov.dev/auth/openid/mobile-redirect"
      ]
      launch_url    = "https://audiobookshelf.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/audiobookshelf.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/audiobookshelf-light.svg"
    }
    autobrr = {
      name          = "Autobrr"
      callback_urls = ["https://autobrr.nasenov.dev/api/auth/oidc/callback"]
      launch_url    = "https://autobrr.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/autobrr.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/autobrr-light.svg"
    }
    flux_operator = {
      name          = "Flux Operator"
      callback_urls = ["https://flux-operator.nasenov.dev/oauth2/callback"]
      launch_url    = "https://flux-operator.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/flux-operator.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/flux-operator-light.svg"
    }
    grafana = {
      name          = "Grafana"
      callback_urls = ["https://grafana.nasenov.dev/login/generic_oauth"]
      launch_url    = "https://grafana.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/grafana.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/grafana-light.svg"
    }
    hermes_agent = {
      name = "Hermes Agent"
      callback_urls = [
        "https://hermes-agent.nasenov.dev/auth/callback",
        "https://hermes-agent-dashboard.nasenov.dev/auth/callback"
      ]
      launch_url    = "https://hermes-agent-dashboard.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/hermes-agent.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/hermes-agent-light.svg"
      is_public     = true
    }
    home_assistant = {
      name          = "Home Assistant"
      callback_urls = ["https://home-assistant.nasenov.dev/auth/oidc/callback"]
      launch_url    = "https://home-assistant.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/home-assistant.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/home-assistant-light.svg"
    }
    hubble = {
      name          = "Hubble"
      callback_urls = ["https://hubble.nasenov.dev/oauth2/callback"]
      launch_url    = "https://hubble.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/cilium.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/cilium-light.svg"
    }
    miniflux = {
      name          = "Miniflux"
      callback_urls = ["https://miniflux.nasenov.dev/oauth2/oidc/callback"]
      launch_url    = "https://miniflux.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/miniflux.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/miniflux-light.svg"
    }
    qui = {
      name          = "Qui"
      callback_urls = ["https://qui.nasenov.dev/api/auth/oidc/callback"]
      launch_url    = "https://qui.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/qui.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/qui-light.svg"
    }
    radarr = {
      name          = "Radarr"
      callback_urls = ["https://radarr.nasenov.dev/signin-oidc"]
      launch_url    = "https://radarr.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/radarr.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/radarr-light.svg"
    }
    sonarr = {
      name          = "Sonarr"
      callback_urls = ["https://sonarr.nasenov.dev/signin-oidc"]
      launch_url    = "https://sonarr.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/sonarr.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/sonarr-light.svg"
    }
    sure = {
      name          = "Sure"
      callback_urls = ["https://sure.nasenov.dev/auth/pocketid/callback"]
      launch_url    = "https://sure.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/sure-finance.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/sure-finance-light.svg"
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
    vikunja = {
      name          = "Vikunja"
      callback_urls = ["https://vikunja.nasenov.dev/auth/openid/pocketid/callback"]
      launch_url    = "https://vikunja.nasenov.dev"
      logo_url      = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/vikunja.svg"
      dark_logo_url = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg/vikunja-light.svg"
      pkce          = false
    }
  }
}
