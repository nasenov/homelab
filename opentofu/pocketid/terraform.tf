terraform {
  required_version = ">= 1.6.0"

  backend "s3" {
    region                      = "auto"
    bucket                      = "tfstate"
    key                         = "pocketid/terraform.tfstate"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }

  required_providers {
    pocketid = {
      source  = "pocket-id/pocketid"
      version = "3.0.0"
    }
    bitwarden-secrets = {
      source  = "bitwarden/bitwarden-secrets"
      version = "1.0.1"
    }
  }
}
