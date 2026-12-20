locals {
  s3_owner       = "nasenov"
  s3_buckets     = toset(["postgres", "sure", "volsync"])
  s3_access_keys = setunion(local.s3_buckets, toset(["rclone"]))
}

resource "truenas_dataset" "s3" {
  name = "${truenas_pool.tank.name}/s3"

  lifecycle {
    prevent_destroy = true
  }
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

data "bitwarden-secrets_secret" "r2_secret_access_key" {
  id = "ff680c5d-77d9-49a4-8e7d-b4b000ea95f9"
}

resource "truenas_cloudsync_credentials" "r2" {
  name = "r2"

  provider_config = jsonencode({
    type          = "S3"
    region        = "auto"
    skip_region   = true
    access_key_id = "f708719c4558047b75512d24f46a1e7f"
  })

  provider_secrets_wo = jsonencode({
    endpoint          = data.bitwarden-secrets_secret.r2_endpoint.value
    secret_access_key = data.bitwarden-secrets_secret.r2_secret_access_key.value
  })

  provider_secrets_wo_version = 4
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

output "s3_access_keys" {
  value = {
    for key in local.s3_access_keys : key => {
      access_key_id            = truenas_s3_access_key.this[key].access_key
      bsm_access_key_secret_id = bitwarden-secrets_secret.access_key_secret[key].id
    }
  }
}
