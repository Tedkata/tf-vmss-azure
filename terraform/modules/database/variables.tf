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

variable "subnet_id" {
    type = string
    description = "Subnet id for the specified resource"
}

#PSQL specific
variable "psqladmin_password" {
    type = string
    description = "Password for the admin account of psql"
    sensitive = true
}