locals {
  domain        = "nasenov.dev"
  selfhst_icons = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg"

  clients = {
    alertmanager = {
      name          = "Alertmanager"
      launch_url    = "https://alertmanager.${local.domain}"
      callback_urls = ["https://alertmanager.${local.domain}/oauth2/callback"]
      logo_url      = "${local.selfhst_icons}/prometheus.svg"
      dark_logo_url = "${local.selfhst_icons}/prometheus-light.svg"
    }
    audiobookshelf = {
      name       = "Audiobookshelf"
      launch_url = "https://audiobookshelf.${local.domain}"
      callback_urls = [
        "https://audiobookshelf.${local.domain}/auth/openid/callback",
        "https://audiobookshelf.${local.domain}/auth/openid/mobile-redirect"
      ]
      logo_url      = "${local.selfhst_icons}/audiobookshelf.svg"
      dark_logo_url = "${local.selfhst_icons}/audiobookshelf-light.svg"
    }
    autobrr = {
      name          = "Autobrr"
      launch_url    = "https://autobrr.${local.domain}"
      callback_urls = ["https://autobrr.${local.domain}/api/auth/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/autobrr.svg"
      dark_logo_url = "${local.selfhst_icons}/autobrr-light.svg"
    }
    bazarr = {
      name          = "Bazarr"
      launch_url    = "https://bazarr.${local.domain}"
      callback_urls = ["https://bazarr.${local.domain}/auth/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/bazarr.svg"
      dark_logo_url = "${local.selfhst_icons}/bazarr-light.svg"
    }
    flux_operator = {
      name          = "Flux Operator"
      launch_url    = "https://flux-operator.${local.domain}"
      callback_urls = ["https://flux-operator.${local.domain}/oauth2/callback"]
      logo_url      = "${local.selfhst_icons}/flux-operator.svg"
      dark_logo_url = "${local.selfhst_icons}/flux-operator-light.svg"
    }
    gatus = {
      name          = "Gatus"
      launch_url    = "https://gatus.${local.domain}"
      callback_urls = ["https://gatus.${local.domain}/authorization-code/callback"]
      logo_url      = "${local.selfhst_icons}/gatus.svg"
      dark_logo_url = "${local.selfhst_icons}/gatus-light.svg"
      pkce          = false
    }
    grafana = {
      name          = "Grafana"
      launch_url    = "https://grafana.${local.domain}"
      callback_urls = ["https://grafana.${local.domain}/login/generic_oauth"]
      logo_url      = "${local.selfhst_icons}/grafana.svg"
      dark_logo_url = "${local.selfhst_icons}/grafana-light.svg"
    }
    home_assistant = {
      name          = "Home Assistant"
      launch_url    = "https://home-assistant.${local.domain}"
      callback_urls = ["https://home-assistant.${local.domain}/auth/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/home-assistant.svg"
      dark_logo_url = "${local.selfhst_icons}/home-assistant-light.svg"
    }
    hubble = {
      name          = "Hubble"
      launch_url    = "https://hubble.${local.domain}"
      callback_urls = ["https://hubble.${local.domain}/oauth2/callback"]
      logo_url      = "${local.selfhst_icons}/cilium.svg"
      dark_logo_url = "${local.selfhst_icons}/cilium-light.svg"
    }
    miniflux = {
      name          = "Miniflux"
      launch_url    = "https://miniflux.${local.domain}"
      callback_urls = ["https://miniflux.${local.domain}/oauth2/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/miniflux.svg"
      dark_logo_url = "${local.selfhst_icons}/miniflux-light.svg"
    }
    qui = {
      name          = "Qui"
      launch_url    = "https://qui.${local.domain}"
      callback_urls = ["https://qui.${local.domain}/api/auth/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/qui.svg"
      dark_logo_url = "${local.selfhst_icons}/qui-light.svg"
    }
    radarr = {
      name          = "Radarr"
      launch_url    = "https://radarr.${local.domain}"
      callback_urls = ["https://radarr.${local.domain}/signin-oidc"]
      logo_url      = "${local.selfhst_icons}/radarr.svg"
      dark_logo_url = "${local.selfhst_icons}/radarr-light.svg"
    }
    recyclarr = {
      name          = "Recyclarr"
      launch_url    = "https://recyclarr.${local.domain}"
      callback_urls = ["https://recyclarr.${local.domain}/auth/oidc/callback"]
      logo_url      = "${local.selfhst_icons}/recyclarr.svg"
      dark_logo_url = "${local.selfhst_icons}/recyclarr-light.svg"
    }
    silo = {
      name       = "Silo"
      launch_url = "https://silo.${local.domain}"
      callback_urls = [
        "https://silo.${local.domain}/api/v2/auth/oauth/callback",
        "https://silo.${local.domain}/api/v2/auth/oauth/5/callback"
      ]
      logo_url      = "${local.selfhst_icons}/silo-media-server.svg"
      dark_logo_url = "${local.selfhst_icons}/silo-media-server-light.svg"
    }
    sonarr = {
      name          = "Sonarr"
      launch_url    = "https://sonarr.${local.domain}"
      callback_urls = ["https://sonarr.${local.domain}/signin-oidc"]
      logo_url      = "${local.selfhst_icons}/sonarr.svg"
      dark_logo_url = "${local.selfhst_icons}/sonarr-light.svg"
    }
    sure = {
      name          = "Sure"
      launch_url    = "https://sure.${local.domain}"
      callback_urls = ["https://sure.${local.domain}/auth/pocketid/callback"]
      logo_url      = "${local.selfhst_icons}/sure-finance.svg"
      dark_logo_url = "${local.selfhst_icons}/sure-finance-light.svg"
    }
    victoria_logs = {
      name          = "VictoriaLogs"
      launch_url    = "https://victoria-logs.${local.domain}"
      callback_urls = ["https://victoria-logs.${local.domain}/oauth2/callback"]
      logo_url      = "${local.selfhst_icons}/victorialogs.svg"
      dark_logo_url = "${local.selfhst_icons}/victorialogs-light.svg"
    }
    victoria_metrics = {
      name          = "VictoriaMetrics"
      launch_url    = "https://victoria-metrics.${local.domain}"
      callback_urls = ["https://victoria-metrics.${local.domain}/oauth2/callback"]
      logo_url      = "${local.selfhst_icons}/victoriametrics.svg"
      dark_logo_url = "${local.selfhst_icons}/victoriametrics-light.svg"
    }
    vikunja = {
      name          = "Vikunja"
      launch_url    = "https://vikunja.${local.domain}"
      callback_urls = ["https://vikunja.${local.domain}/auth/openid/pocketid"]
      logo_url      = "${local.selfhst_icons}/vikunja.svg"
      dark_logo_url = "${local.selfhst_icons}/vikunja-light.svg"
      pkce          = false
    }
  }
}
