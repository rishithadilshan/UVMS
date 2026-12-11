resource "azurerm_network_security_group" "uvms" {
  name                = "${var.name_prefix}-nsg"
  location            = azurerm_resource_group.uvms.location
  resource_group_name = azurerm_resource_group.uvms.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "ssh" {
  name                        = "allow-ssh-from-approved-cidr"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.allowed_ssh_cidr
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.uvms.name
  network_security_group_name = azurerm_network_security_group.uvms.name
}

resource "azurerm_network_security_rule" "app" {
  name                        = "allow-uvms-app"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = tostring(var.app_port)
  source_address_prefix       = var.allowed_app_cidr
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.uvms.name
  network_security_group_name = azurerm_network_security_group.uvms.name
}
