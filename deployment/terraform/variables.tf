variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a UUID."
  }
}

variable "resource_group_name" {
  description = "Name of the Azure resource group to create."
  type        = string
  default     = "uvms-rg"
}

variable "location" {
  description = "Azure region for the UVMS resources."
  type        = string
  default     = "eastus"
}

variable "name_prefix" {
  description = "Short prefix used to name Azure resources."
  type        = string
  default     = "uvms"

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{1,20}$", var.name_prefix))
    error_message = "name_prefix must contain 1-20 letters, numbers, or hyphens."
  }
}

variable "admin_username" {
  description = "Linux VM administrator name. Password authentication is disabled."
  type        = string
  default     = "azureuser"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]*[$]?$", var.admin_username))
    error_message = "admin_username must be a valid Linux account name."
  }
}

variable "ssh_public_key" {
  description = "SSH public key installed for the VM administrator. Never provide a private key."
  type        = string

  validation {
    condition     = can(regex("^(ssh-rsa|ssh-ed25519|ecdsa-sha2-nistp[0-9]+) ", trimspace(var.ssh_public_key)))
    error_message = "ssh_public_key must be an OpenSSH RSA, Ed25519, or ECDSA public key."
  }
}

variable "allowed_ssh_cidr" {
  description = "Single IPv4 CIDR range allowed to connect to SSH (port 22)."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.allowed_ssh_cidr))
    error_message = "allowed_ssh_cidr must be a valid IPv4 CIDR range."
  }
}

variable "allowed_app_cidr" {
  description = "IPv4 CIDR range allowed to access the UVMS app port."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.allowed_app_cidr))
    error_message = "allowed_app_cidr must be a valid IPv4 CIDR range."
  }
}

variable "app_port" {
  description = "Host port exposed by the Docker Compose frontend service."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535 && floor(var.app_port) == var.app_port
    error_message = "app_port must be an integer between 1 and 65535."
  }
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "os_disk_size_gb" {
  description = "Managed OS disk size in GiB."
  type        = number
  default     = 30

  validation {
    condition     = var.os_disk_size_gb >= 30 && floor(var.os_disk_size_gb) == var.os_disk_size_gb
    error_message = "os_disk_size_gb must be an integer of at least 30 GiB."
  }
}

variable "vnet_address_space" {
  description = "IPv4 address space for the virtual network."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vnet_address_space))
    error_message = "vnet_address_space must be a valid IPv4 CIDR range."
  }
}

variable "subnet_address_prefix" {
  description = "IPv4 address prefix for the VM subnet, inside vnet_address_space."
  type        = string
  default     = "10.20.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.subnet_address_prefix))
    error_message = "subnet_address_prefix must be a valid IPv4 CIDR range."
  }
}

variable "tags" {
  description = "Tags applied to Azure resources."
  type        = map(string)
  default = {
    application = "UVMS"
    managed_by  = "Terraform"
  }
}
