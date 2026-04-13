# Vnets & Subnets
resource "azurerm_virtual_network" "vnet" {
    name                = "vnet-${var.environment}-01"
    location            = var.location
    resource_group_name = var.resource_group_name
    address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "subnets" {
  for_each = local.subnets

  name                 = each.value.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value.address_prefix]
}


# Network Security Groups
resource "azurerm_network_security_group" "lb_nsg" {
  name                = "nsg-lb-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_group" "app_nsg" {
  name                = "nsg-vmss-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_group" "db_nsg" {
  name                = "nsg-db-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

# NSG Rules
resource "azurerm_network_security_rule" "lb_http" {
  name                        = "allow-http"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.lb_nsg.name
}

resource "azurerm_network_security_rule" "app_http_from_lb" {
  name                        = "allow-http-from-lb"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"

  source_address_prefix       = local.subnets["lb"].address_prefix
  destination_address_prefix  = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_nsg.name
}

resource "azurerm_network_security_rule" "db_from_app" {
  name                        = "allow-postgres"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "5432"

  source_address_prefix       = local.subnets["app"].address_prefix
  destination_address_prefix  = "*"

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.db_nsg.name
}

# NSG-Subnet Association
resource "azurerm_subnet_network_security_group_association" "assoc" {
  for_each = {
    lb  = azurerm_network_security_group.lb_nsg.id
    app = azurerm_network_security_group.app_nsg.id
    db  = azurerm_network_security_group.db_nsg.id
  }

  subnet_id                 = azurerm_subnet.subnets[each.key].id
  network_security_group_id = each.value
}