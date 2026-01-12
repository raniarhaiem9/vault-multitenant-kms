terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.0"
    }
  }

   backend "s3" {

    endpoints = {
      s3 = "https://digitaloceanspaces-endpoint"
    }

    bucket = "bucket-name"
    key    = "terraform/terraform.tfstate"

    # Deactivate a few AWS-specific checks
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_s3_checksum            = true
    region                      = "region"

    # Enable state locking with a lockfile
    use_lockfile                = true
  }
}

provider "vault" {
  address = "https://vault-addr"
  token   = var.vault_token
}






 
