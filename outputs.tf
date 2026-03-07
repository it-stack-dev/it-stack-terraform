output "proxy_public_ip" {
  description = "Public IP of lab-proxy1 (SSH jump host + Traefik entry point)"
  value       = module.vm["lab-proxy1"].public_ip
}

output "ssh_command" {
  description = "SSH command to connect to lab-proxy1"
  value       = "ssh ${var.admin_username}@${module.vm["lab-proxy1"].public_ip}"
}

output "ssh_jump_example" {
  description = "SSH jump command to reach an internal server via lab-proxy1"
  value       = "ssh -J ${var.admin_username}@${module.vm["lab-proxy1"].public_ip} ${var.admin_username}@10.0.50.11"
}

output "server_ips" {
  description = "Private IPs of all servers"
  value = {
    for name, vm in module.vm : name => vm.private_ip
  }
}

output "ansible_inventory_hint" {
  description = "Reminder to update Ansible inventory with these IPs"
  value       = "Update it-stack-ansible/inventory/hosts.ini with the IPs above, then run: make deploy-phase1"
}
