output "resource_group_name" {
  description = "Name of the resource group containing the UVMS deployment."
  value       = azurerm_resource_group.uvms.name
}

output "vm_name" {
  description = "Name of the UVMS Linux virtual machine."
  value       = azurerm_linux_virtual_machine.uvms.name
}

output "vm_public_ip" {
  description = "Public IPv4 address of the UVMS virtual machine."
  value       = azurerm_public_ip.uvms.ip_address
}

output "app_url" {
  description = "Application URL, subject to the configured network rules."
  value       = "http://${azurerm_public_ip.uvms.ip_address}:${var.app_port}"
}

output "ssh_command" {
  description = "SSH command for connecting from an allowed source address."
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.uvms.ip_address}"
}

output "ansible_inventory_entry" {
  description = "Host entry to add under the [azure] inventory group."
  value       = "uvms-prod ansible_host=${azurerm_public_ip.uvms.ip_address} ansible_user=${var.admin_username}"
}
