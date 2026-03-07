output "vm_id"         { value = azurerm_linux_virtual_machine.vm.id }
output "private_ip"    { value = azurerm_network_interface.vm.private_ip_address }
output "public_ip"     { value = var.public_ip_enabled ? azurerm_public_ip.vm[0].ip_address : null }
output "vm_name"       { value = azurerm_linux_virtual_machine.vm.name }
