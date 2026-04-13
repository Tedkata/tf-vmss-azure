resource "azurerm_postgresql_flexible_server" "db" {
  name                          = "psql-${var.environment}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "14"
  delegated_subnet_id           = var.subnet_id
  public_network_access_enabled = false
  administrator_login           = "psqladmin"
  administrator_password        = var.psqladmin_password
  zone                          = "1"

  storage_mb   = 32768
  storage_tier = "P4"

  sku_name   = "B_Standard_B1ms"
}


resource "azurerm_postgresql_flexible_server_database" "db" {
  name      = "nginxdb"
  server_id = azurerm_postgresql_flexible_server.db.id
  collation = "en_US.utf8"
  charset   = "UTF8"

  # prevent the possibility of accidental data loss
  lifecycle {
    prevent_destroy = true
  }
}
