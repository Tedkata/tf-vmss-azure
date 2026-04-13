resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  name                = "vmss-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard_F2" # Can be vertically scaled
  instances           = 2
  admin_username      = "adminuser"

  custom_data = base64encode(file("${path.module}/vmScript.sh"))

  admin_ssh_key {
    username   = "adminuser"
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "vmss-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_id

      load_balancer_backend_address_pool_ids = var.backend_pool_ids #Connects backend pool of lb to the vmss for routing
    }
  }
}

# Monitoring
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_monitor_diagnostic_setting" "vmss_diag" {
  name                       = "vmss-diagnostics"
  target_resource_id         = azurerm_linux_virtual_machine_scale_set.vmss.id # Targets our vmss
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_metric {
    category = "AllMetrics"
  }
}