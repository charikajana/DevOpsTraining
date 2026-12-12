terraform {
  required_version = ">= 1.6.0"
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 6.0.0"
    }
  }
}

# Reads global credentials automatically from ~/.oci/config ([DEFAULT] profile)
provider "oci" {
  config_file_profile = "DEFAULT"
}
