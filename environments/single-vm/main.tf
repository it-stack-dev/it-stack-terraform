terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
}

provider "azurerm" {
  features {}
}

# ─── Variables ────────────────────────────────────────────────────────────────
variable "resource_group_name" { default = "rg-it-stack-lab-single" }
variable "location"            { default = "eastus" }
variable "admin_username"      { default = "itstack" }
variable "ssh_public_key"      { sensitive = true }
variable "vm_size"             { default = "Standard_D8s_v4" }  # 8 vCPU / 32 GB ~$0.38/hr
variable "os_disk_size_gb"     { default = 128 }                # larger for Docker volumes
variable "auto_shutdown_time"  { default = "2200" }

locals {
  tags = {
    project     = "it-stack"
    environment = "lab-single"
    managed_by  = "terraform"
  }
}

# ─── Networking ───────────────────────────────────────────────────────────────
resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-it-stack-lab"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  address_space       = ["10.0.50.0/24"]
  tags                = local.tags
}

resource "azurerm_subnet" "lab" {
  name                 = "snet-servers"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.0.50.0/24"]
}

resource "azurerm_network_security_group" "lab" {
  name                = "nsg-it-stack-lab"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = local.tags

  security_rule {
    name = "SSH"; priority = 100; direction = "Inbound"; access = "Allow"
    protocol = "Tcp"; source_port_range = "*"; destination_port_range = "22"
    source_address_prefix = "*"; destination_address_prefix = "*"
  }
  security_rule {
    name = "Web"; priority = 200; direction = "Inbound"; access = "Allow"
    protocol = "Tcp"; source_port_range = "*"
    destination_port_ranges = ["80","443","8080","8443","8065","9000","3000","8069","5601"]
    source_address_prefix = "*"; destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "lab" {
  subnet_id                 = azurerm_subnet.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

# ─── VM ───────────────────────────────────────────────────────────────────────
module "lab_vm" {
  source = "../../modules/lab-vm"

  vm_name             = "lab-single"
  private_ip          = "10.0.50.10"
  vm_size             = var.vm_size
  role                = "All IT-Stack services via Docker Compose"
  public_ip_enabled   = true
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  subnet_id           = azurerm_subnet.lab.id
  nsg_id              = azurerm_network_security_group.lab.id
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  os_disk_size_gb     = var.os_disk_size_gb
  auto_shutdown_time  = var.auto_shutdown_time
  tags                = local.tags
}

# ─── Outputs ──────────────────────────────────────────────────────────────────
output "public_ip"    { value = module.lab_vm.public_ip }
output "ssh_command"  { value = "ssh ${var.admin_username}@${module.lab_vm.public_ip}" }
output "vm_size"      { value = var.vm_size }
output "next_steps"   {
  value = <<-EOT
    1. SSH in:      ssh ${var.admin_username}@${module.lab_vm.public_ip}
    2. Clone repos: git clone https://github.com/it-stack-dev/it-stack-ansible.git
    3. Run labs:    cd it-stack-dev && pwsh scripts/test-local-docker.ps1 -Phase 1
    4. Shutdown:    az vm deallocate -g ${var.resource_group_name} -n lab-single
  EOT
}
