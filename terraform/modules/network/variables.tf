# General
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