output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "vm_private_ips" {
  value = { for k, nic in azurerm_network_interface.vm : k => nic.private_ip_address }
}
