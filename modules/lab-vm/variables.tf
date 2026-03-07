variable "vm_name"             { type = string }
variable "private_ip"          { type = string }
variable "vm_size"             { type = string }
variable "role"                { type = string; default = "" }
variable "resource_group_name" { type = string }
variable "location"            { type = string }
variable "subnet_id"           { type = string }
variable "nsg_id"              { type = string }
variable "admin_username"      { type = string }
variable "ssh_public_key"      { type = string; sensitive = true }
variable "os_disk_size_gb"     { type = number; default = 64 }
variable "auto_shutdown_time"  { type = string; default = "2200" }
variable "auto_shutdown_tz"    { type = string; default = "UTC" }
variable "public_ip_enabled"   { type = bool;   default = false }
variable "tags"                { type = map(string); default = {} }
