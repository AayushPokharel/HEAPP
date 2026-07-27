output "linux_vm_private_ip"   { value = azurerm_linux_virtual_machine.web.private_ip_address }
output "windows_vm_private_ip" { value = azurerm_windows_virtual_machine.db.private_ip_address }
