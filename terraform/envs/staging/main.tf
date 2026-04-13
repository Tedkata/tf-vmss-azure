terraform {
  required_version = ">=1.0.0"

  required_providers {
    azurerm = {
        source = "hashicorp/azurerm"
        version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tf-staging"                      # resource group which contains storage acc for tf state files (blob)
    storage_account_name = "sttfstaging01"                      # name of the storage acc with the tf state files (blob)
    container_name       = "tfstatefiles"                       # container with the state files
    key                  = "tf-staging.tfstate"                 # the state file object
    subscription_id      = "asd6a5s-acsc-asss-dd2d-acsa2dxz"    # your azure subscription id
  }
}

provider "azurerm" {
    features {}

    client_id       = var.client_id
    client_secret   = var.client_secret # No worries, will be passed in pipeline on repo level (org secrets)
    tenant_id       = var.tenant_id
    subscription_id = var.subscription_id
}

# --------------------------------------
# Resource Group
# --------------------------------------
resource "azurerm_resource_group" "rg" {
    name     = var.resource_group_name
    location = var.location
}

module "network" {
    source = "../../modules/network"

    resource_group_name    = azurerm_resource_group.rg.name
    location               = var.location
    environment            = var.environment
    vnet_address_space     = var.vnet_address_space

    providers = {
      azurerm = azurerm
    }
}

module "vmss" {
    source = "../../modules/vmss"

    resource_group_name = azurerm_resource_group.rg.name
    location            = var.location
    environment         = var.environment
    ssh_public_key      = var.ssh_public_key
    backend_pool_ids    = module.loadbalancer.backend_pool_ids # Connect to lb

    subnet_id           = module.network.subnet_ids["app"]

    providers = {
      azurerm = azurerm
    }
}

module "loadbalancer" {
    source = "../../modules/loadbalancer"

    resource_group_name = azurerm_resource_group.rg.name
    location            = var.location
    environment         = var.environment
    vmss_id             = module.vmss.vmss_id # Connect to vmss

    subnet_id           = module.network.subnet_ids["lb"]

    providers = {
      azurerm = azurerm
    }

}

module "database" {
    source = "../../modules/database"

    resource_group_name = azurerm_resource_group.rg.name
    location            = var.location
    environment         = var.environment

    subnet_id           = module.network.subnet_ids["db"]

    psqladmin_password  = var.psqladmin_password

    providers = {
      azurerm = azurerm
    }
}

