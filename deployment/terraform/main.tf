resource "azurerm_resource_group" "uvms" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "uvms" {
  name                = "${var.name_prefix}-vnet"
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.uvms.location
  resource_group_name = azurerm_resource_group.uvms.name
  tags                = var.tags
}

resource "azurerm_subnet" "uvms" {
  name                 = "${var.name_prefix}-subnet"
  resource_group_name  = azurerm_resource_group.uvms.name
  virtual_network_name = azurerm_virtual_network.uvms.name
  address_prefixes     = [var.subnet_address_prefix]
}

resource "azurerm_public_ip" "uvms" {
  name                = "${var.name_prefix}-public-ip"
  location            = azurerm_resource_group.uvms.location
  resource_group_name = azurerm_resource_group.uvms.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "uvms" {
  name                = "${var.name_prefix}-nic"
  location            = azurerm_resource_group.uvms.location
  resource_group_name = azurerm_resource_group.uvms.name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.uvms.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.uvms.id
  }
}

resource "azurerm_network_interface_security_group_association" "uvms" {
  network_interface_id      = azurerm_network_interface.uvms.id
  network_security_group_id = azurerm_network_security_group.uvms.id
}

resource "azurerm_linux_virtual_machine" "uvms" {
  name                            = "${var.name_prefix}-vm"
  computer_name                   = "${var.name_prefix}-vm"
  resource_group_name             = azurerm_resource_group.uvms.name
  location                        = azurerm_resource_group.uvms.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.uvms.id]
  tags                            = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = trimspace(var.ssh_public_key)
  }

  os_disk {
    name                 = "${var.name_prefix}-os-disk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}
