terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.44.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.9.1"
    }
  }
}

provider "azurerm" {
  features {
    virtual_machine {
      delete_os_disk_on_deletion     = true
      skip_shutdown_and_force_delete = true
    }
  }
  subscription_id = var.azure_subscription_id

  ## Required if using Azure Enterprise App for Auth
  #  client_id     = var.azure_client_id
  #  client_secret = var.azure_client_secret

  #  tenant_id       = var.azure_tenant_id
  #  environment     = "public"
}
