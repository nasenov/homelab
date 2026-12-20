resource "truenas_network_interface" "eno1" {
  name = "eno1"
  type = "PHYSICAL"
}

resource "truenas_network_interface" "enp2s0" {
  name = "enp2s0"
  type = "PHYSICAL"
}

resource "truenas_network_interface" "bond0" {
  name             = "bond0"
  ipv4_dhcp        = true
  type             = "LINK_AGGREGATION"
  lag_protocol     = "LACP"
  xmit_hash_policy = "LAYER2+3"
  lacpdu_rate      = "FAST"
  lag_ports        = ["eno1", "enp2s0"]
}

data "bitwarden-secrets_secret" "truenas_cloudflare_dns_api_token" {
  id = "784e423e-8c05-40e0-9edb-2f1197e9faa1"
}

resource "truenas_acme_dns_authenticator" "cloudflare" {
  name                          = "cloudflare"
  attributes                    = jsonencode({ authenticator = "cloudflare" })
  attributes_secrets_wo         = jsonencode({ api_token = data.bitwarden-secrets_secret.truenas_cloudflare_dns_api_token.value })
  attributes_secrets_wo_version = 1
}

resource "truenas_certificate" "csr" {
  name             = "truenas-csr"
  create_type      = "CERTIFICATE_CREATE_CSR"
  key_type         = "EC"
  ec_curve         = "SECP384R1"
  common           = "truenas.nasenov.dev"
  san              = ["truenas.nasenov.dev"]
  digest_algorithm = "SHA384"
  store_privatekey = false
}

resource "truenas_certificate" "this" {
  name               = "truenas"
  create_type        = "CERTIFICATE_CREATE_ACME"
  csr_id             = truenas_certificate.csr.id
  acme_directory_uri = "https://acme-v02.api.letsencrypt.org/directory"
  tos                = true
  renew_days         = 10

  dns_mapping = {
    "DNS:truenas.nasenov.dev" = truenas_acme_dns_authenticator.cloudflare.id
  }
}

resource "truenas_system_general" "this" {
  timezone       = "Europe/Sofia"
  ui_certificate = truenas_certificate.this.id
}

data "bitwarden-secrets_secret" "discord_alert_webhook_url" {
  id = "ad73bbd1-4413-454f-9e61-b522010a878c"
}

resource "truenas_alert_service" "discord" {
  name    = "Discord"
  level   = "INFO"
  enabled = true

  attributes                    = jsonencode({ type = "Slack" })
  attributes_secrets_wo         = jsonencode({ url = data.bitwarden-secrets_secret.discord_alert_webhook_url.value })
  attributes_secrets_wo_version = 1
}

resource "truenas_pool" "tank" {
  name          = "tank"
  autotrim      = true
  checksum      = "ON"
  deduplication = "OFF"

  topology = {
    data = [{ type = "MIRROR", disks = ["S754NX0X911196W", "S754NX0X604886R"] }]
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_scrub_task" "tank_weekly" {
  pool      = truenas_pool.tank.id
  threshold = 35
  enabled   = true

  schedule = {
    minute = "00"
    hour   = "00"
    dom    = "*"
    month  = "*"
    dow    = "7" # Sunday
  }
}

resource "truenas_dataset" "media" {
  name = "${truenas_pool.tank.name}/media"

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_dataset" "s3" {
  name = "${truenas_pool.tank.name}/s3"

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_dataset" "vms" {
  name = "${truenas_pool.tank.name}/vms"

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_service" "nfs" {
  name    = "nfs"
  enabled = true
  running = true
}

resource "truenas_nfs_config" "this" {
  protocols     = ["NFSV4"]
  allow_nonroot = true
}

resource "truenas_nfs_share" "media" {
  path    = truenas_dataset.media.mountpoint
  enabled = true
}

resource "truenas_group" "k8s" {
  name = "k8s"
  gid  = 1000
}

resource "truenas_user" "k8s" {
  username          = "k8s"
  full_name         = "kubernetes"
  uid               = 1000
  group             = truenas_group.k8s.id
  home              = "/var/empty"
  shell             = "/usr/sbin/nologin"
  password_disabled = true
}

resource "truenas_service" "s3" {
  name    = "s3"
  enabled = true
  running = true
}

resource "truenas_s3_config" "this" {
  listeners = [{ address = "0.0.0.0", port = 9000, tls = true }]
  servers   = 1
  log_level = "NOTICE"
}

data "bitwarden-secrets_secret" "r2_endpoint" {
  id = "b08262d2-596b-4259-84d4-b491009d62cc"
}

data "bitwarden-secrets_secret" "r2_access_key_id" {
  id = "b1e33929-368e-4880-b854-b49100937b5b"
}

data "bitwarden-secrets_secret" "r2_secret_access_key" {
  id = "7e54ebca-4cc1-4155-8388-b49100939f0d"
}

resource "truenas_cloudsync_credentials" "r2" {
  name = "r2"

  provider_config = jsonencode({
    type        = "S3"
    region      = "auto"
    skip_region = true
  })

  provider_secrets_wo = jsonencode({
    endpoint          = data.bitwarden-secrets_secret.r2_endpoint.value
    access_key_id     = data.bitwarden-secrets_secret.r2_access_key_id.value
    secret_access_key = data.bitwarden-secrets_secret.r2_secret_access_key.value
  })

  provider_secrets_wo_version = 2
}

resource "truenas_s3_bucket" "this" {
  for_each = local.s3_buckets

  name    = each.key
  dataset = "${truenas_dataset.s3.name}/${each.key}"
  owner   = local.s3_owner
}

resource "truenas_s3_access_key" "this" {
  for_each = local.s3_access_keys

  name     = each.key
  username = local.s3_owner
}

resource "bitwarden-secrets_secret" "access_key" {
  for_each = { rclone = truenas_s3_access_key.this["rclone"] }

  key        = "${upper(each.key)}_S3_ACCESS_KEY"
  value      = each.value.access_key
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/truenas)"
}

resource "bitwarden-secrets_secret" "access_key_secret" {
  for_each = truenas_s3_access_key.this

  key        = "${upper(each.key)}_S3_ACCESS_KEY_SECRET"
  value      = each.value.secret
  project_id = "8750bf6a-3102-4b1c-9caf-679556a08aa0"
  note       = "Managed by OpenTofu (opentofu/truenas)"
}

data "truenas_dataset" "bucket" {
  for_each = local.s3_buckets

  name = "${truenas_dataset.s3.name}/${each.key}"
}

data "bitwarden-secrets_secret" "r2_encryption_password" {
  id = "875e134d-3a5c-4d7d-8dd0-b49100a394b8"
}

data "bitwarden-secrets_secret" "r2_encryption_salt" {
  id = "06c6fd14-6e68-41d8-809e-b49100a3b1a2"
}

resource "truenas_cloudsync_task" "bucket_backup" {
  for_each = local.s3_buckets

  description   = "S3 ${each.key} - Cloudflare R2"
  path          = data.truenas_dataset.bucket[each.key].mountpoint
  credentials   = truenas_cloudsync_credentials.r2.id
  direction     = "PUSH"
  transfer_mode = "SYNC"

  attributes = jsonencode({
    bucket    = "truenas"
    folder    = "/s3/${each.key}"
    fast_list = true
  })

  schedule = {
    minute = "0"
    hour   = "0"
    dom    = "*"
    month  = "*"
    dow    = "*"
  }

  snapshot  = true
  exclude   = [".truenas_s3/"]
  transfers = 16

  encryption            = true
  encryption_password   = data.bitwarden-secrets_secret.r2_encryption_password.value
  encryption_salt       = data.bitwarden-secrets_secret.r2_encryption_salt.value
  encryption_wo_version = 1
}

resource "truenas_docker_config" "this" {
  pool                 = "tank"
  enable_image_updates = false
}

resource "truenas_catalog_config" "this" {
  preferred_trains = ["stable", "community"]
}

resource "truenas_app" "this" {
  for_each = toset([for f in fileset(path.module, "resources/apps/*/compose.yaml") : split("/", f)[2]])

  name                                    = each.key
  custom_app                              = true
  custom_compose_config_string            = file("${path.module}/resources/apps/${each.key}/compose.yaml")
  custom_compose_config_string_wo         = contains(keys(local.app_secret_overlays), each.key) ? jsonencode(local.app_secret_overlays[each.key].overlay) : null
  custom_compose_config_string_wo_version = contains(keys(local.app_secret_overlays), each.key) ? local.app_secret_overlays[each.key].version : null
  running                                 = true
}

resource "truenas_vm" "win11" {
  name                          = "win11"
  description                   = ""
  memory                        = 8192
  vcpus                         = 4
  cores                         = 4
  threads                       = 1
  cpu_mode                      = "HOST-PASSTHROUGH"
  enable_cpu_topology_extension = false
  pin_vcpus                     = false
  suspend_on_snapshot           = true
  trusted_platform_module       = true
  hyperv_enlightenments         = true
  bootloader                    = "UEFI"
  bootloader_ovmf               = "OVMF_CODE_4M.secboot.fd"
  enable_secure_boot            = true
  autostart                     = false
  hide_from_msr                 = false
  time                          = "LOCAL"
  shutdown_timeout              = 30
  arch_type                     = "x86_64"
  machine_type                  = "pc-q35-6.2"
  command_line_args             = ""
}

resource "truenas_vm_device" "win11_disk" {
  vm    = truenas_vm.win11.id
  order = 1001
  attributes = jsonencode({
    dtype  = "DISK"
    path   = "/dev/zvol/tank/vms/win11-pzmqme"
    type   = "VIRTIO"
    iotype = "THREADS"
    serial = "UISjPfEJ"
  })
}

resource "truenas_vm_device" "win11_nic" {
  vm    = truenas_vm.win11.id
  order = 1002
  attributes = jsonencode({
    dtype      = "NIC"
    type       = "VIRTIO"
    nic_attach = "bond0"
  })
}

resource "truenas_vm_device" "win11_display" {
  vm    = truenas_vm.win11.id
  order = 1003
  attributes = jsonencode({
    dtype      = "DISPLAY"
    type       = "VNC"
    resolution = "1920x1080"
    port       = 5900
    web_port   = 5901
    bind       = "0.0.0.0"
    wait       = false
    web        = false
  })
}
