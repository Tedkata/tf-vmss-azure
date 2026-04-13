output "public_ip" {
  value = azurerm_public_ip.lb_ip.ip_address
}

output "db_fqdn" {
  value = azurerm_postgresql_flexible_server.db.fqdn
}