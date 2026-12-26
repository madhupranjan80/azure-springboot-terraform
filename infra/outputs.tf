output "app_url" { value = "https://${azurerm_linux_web_app.app.default_hostname}" }
output "app_name" { value = azurerm_linux_web_app.app.name }
output "resource_group_name" { value = azurerm_resource_group.rg.name }
output "managed_identity_principal_id" { value = azurerm_linux_web_app.app.identity[0].principal_id }
