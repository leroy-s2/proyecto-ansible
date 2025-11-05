output "id" {
  description = "ID de la VM"
  value       = esxi_guest.vm.id
}

output "name" {
  description = "Nombre de la VM"
  value       = esxi_guest.vm.guest_name
}

output "ip_address" {
  description = "Dirección IP de la VM"
  value       = var.ip_address != "" ? var.ip_address : "DHCP"
}

output "power" {
  description = "Estado de energía"
  value       = esxi_guest.vm.power
}

output "vm_details" {
  description = "Detalles completos de la VM"
  value = {
    name      = esxi_guest.vm.guest_name
    cpus      = var.num_cpus
    memory_mb = var.memory_mb
    disk_gb   = var.disk_size_gb
    network   = var.network_name
    type      = var.vm_type
  }
}
