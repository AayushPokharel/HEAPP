output "app_service_url"      { value = "https://${azurerm_linux_web_app.heapp.default_hostname}" }
output "app_service_name"     { value = azurerm_linux_web_app.heapp.name }
output "app_identity_object_id" {
  value       = azurerm_linux_web_app.heapp.identity[0].principal_id
  description = "System-assigned identity — used later for Key Vault access without secrets."
}
