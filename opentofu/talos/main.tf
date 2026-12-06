data "talos_image_factory_extensions_versions" "this" {
  # renovate: datasource=custom.talos-factory depName=siderolabs/talos
  talos_version = "v1.15.0-beta.1"

  filters = {
    names = [
      "i915",
      "intel-ucode",
      "mei"
    ]
  }
}

resource "talos_image_factory_schematic" "this" {
  schematic = yamlencode({
    customization = {
      extraKernelArgs = [
        "-selinux",
        "audit=0",
        "selinux=0",
        "talos.auditd.disabled=1"
      ]
      systemExtensions = {
        officialExtensions = data.talos_image_factory_extensions_versions.this.extensions_info[*].name
      }
    }
  })
}

data "talos_image_factory_urls" "this" {
  talos_version = data.talos_image_factory_extensions_versions.this.talos_version
  schematic_id  = talos_image_factory_schematic.this.id
  platform      = "metal"
}

resource "talos_machine_secrets" "this" {}

data "talos_machine_configuration" "this" {
  cluster_name     = "homelab"
  machine_type     = "controlplane"
  cluster_endpoint = "https://k8s.nasenov.dev:6443"
  machine_secrets  = talos_machine_secrets.this.machine_secrets

  # renovate: datasource=docker depName=ghcr.io/siderolabs/kubelet
  kubernetes_version = "v1.37.3"

  config_patches = [for file_name in fileset(path.module, "resources/*.yaml") : file("${path.module}/${file_name}")]
}

resource "talos_machine_configuration_apply" "this" {
  for_each = local.controlplanes

  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.this.machine_configuration
  node                        = each.key
  endpoint                    = each.value.ipv4_address

  config_patches = [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "HostnameConfig"
      hostname   = each.key
      auto       = "off"
    }),
    yamlencode({
      version = "v1alpha1"
      machine = {
        logging = {
          destinations = [
            {
              endpoint = "tcp://127.0.0.1:6050/"
              format   = "json_lines"
              extraTags = {
                node = each.key
              }
            }
          ]
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KmsgLogConfig"
      name       = "talos-logs-relay"
      url        = "tcp://127.0.0.1:6050/"
      extraTags = {
        node = each.key
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UnattendedInstallConfig"
      # tuppr requirement
      installer = {
        image = data.talos_image_factory_urls.this.urls.installer
      }
      provisioning = {
        diskSelector = {
          match = "disk.serial == \"${each.value.install_disk_serial}\""
        }
        wipe = false
      }
    })
  ]
}

resource "talos_machine_bootstrap" "this" {
  depends_on = [
    talos_machine_configuration_apply.this
  ]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = talos_machine_configuration_apply.this["k8s-1"].endpoint
}

data "talos_cluster_health" "this" {
  client_configuration   = talos_machine_bootstrap.this.client_configuration
  endpoints              = local.endpoints
  control_plane_nodes    = local.endpoints
  skip_kubernetes_checks = true

  timeouts = {
    read = "5m"
  }
}

data "talos_client_configuration" "this" {
  cluster_name         = data.talos_machine_configuration.this.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = local.endpoints
  nodes                = local.endpoints
}

resource "talos_cluster_kubeconfig" "this" {
  client_configuration = data.talos_cluster_health.this.client_configuration
  node                 = talos_machine_bootstrap.this.node
}
