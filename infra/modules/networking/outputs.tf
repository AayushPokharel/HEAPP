# networking — the contract's return side. One-line wiring for consumers:
#   subnet_id = module.networking.subnet_ids["web"]

output "vnet_id" {
  value       = azurerm_virtual_network.main.id
  description = "The VNet resource id."
}

output "vnet_name" {
  value       = azurerm_virtual_network.main.name
  description = "The VNet name."
}

output "subnet_ids" {
  value       = { for k, s in azurerm_subnet.this : k => s.id }
  description = "Map of subnet key -> subnet id."
}
