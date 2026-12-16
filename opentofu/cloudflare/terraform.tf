terraform {
  required_version = ">= 1.7.0"

  backend "s3" {
    endpoints                   = { s3 = "https://truenas.nasenov.dev:9000" }
    region                      = "auto"
    bucket                      = "opentofu"
    key                         = "cloudflare/terraform.tfstate"
    use_lockfile                = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }

  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.encryption_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      enforced = true
      method   = method.aes_gcm.state
    }

    plan {
      enforced = true
      method   = method.aes_gcm.state
    }
  }

  required_providers {
    bitwarden-secrets = {
      source  = "bitwarden/bitwarden-secrets"
      version = "1.0.1"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
  }
}
