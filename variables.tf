variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
  default     = "rg-it-stack-lab"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "admin_username" {
  description = "SSH admin username for all VMs"
  type        = string
  default     = "itstack"
}

variable "ssh_public_key" {
  description = "SSH public key string (contents of id_rsa.pub)"
  type        = string
  sensitive   = true
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = string
  default     = "10.0.50.0/24"
}

variable "subnet_prefix" {
  description = "Subnet prefix"
  type        = string
  default     = "10.0.50.0/24"
}

variable "auto_shutdown_time" {
  description = "Daily auto-shutdown time (HHmm 24hr UTC)"
  type        = string
  default     = "2200"
}

variable "auto_shutdown_timezone" {
  description = "Timezone for auto-shutdown"
  type        = string
  default     = "UTC"
}

variable "vm_os_disk_size_gb" {
  description = "OS disk size in GB"
  type        = number
  default     = 64
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    project     = "it-stack"
    environment = "lab"
    managed_by  = "terraform"
  }
}
