# Authentication
variable "client_id" {
    description = "The Client ID of the Service Principal"
}

variable "client_secret" {
    description = "The Client Secret of the Service Principal"
}

variable "tenant_id" {
    description = "The Tenant ID of the Azure Entra ID"  
}

variable "subscription_id" {
    description = "The Subscription ID of the Azure Subscription"
}

# # General
variable "resource_group_name" {
    type        = string
    description = "Name of the resource group of the environment"
}

variable "location" {
    type = string
    description = "Location of the resource"
}

variable "environment" {
    type = string
    description = "Environment short code (staging,prod)"
}

# Virtual Network
variable "vnet_address_space" {
    type = list(string)
    description = "Address space of the Vnet"
}

variable "subnet_id" {
    type = string
    description = "Subnet id for the specified resource"
}

# VMSS specific
variable "ssh_public_key" {
    type = string
    description = "SSH public key of the vmss service"
}

variable "backend_pool_ids" {
  type = list(string)
}

#PSQL specific
variable "psqladmin_password" {
    type = string
    description = "Password for the admin account of psql"
    sensitive = true
}