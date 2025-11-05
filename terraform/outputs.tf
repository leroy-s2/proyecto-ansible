# ============================================================================
# Outputs - Información de las VMs creadas
# ============================================================================

output "vm_summary" {
  description = "Resumen de todas las VMs creadas"
  value = {
    for vm_name, vm in module.vms : vm_name => {
      id         = vm.id
      name       = vm.name
      ip_address = vm.ip_address
      power      = vm.power
    }
  }
}

output "ansible_inventory_snippet" {
  description = "Fragmento para añadir al inventario de Ansible"
  value       = <<-EOT
  
  # ==== VMs creadas con Terraform ====
  ${join("\n  ", [for vm_name, vm in module.vms : "${vm_name}:\n    ansible_host: ${vm.ip_address}"])}
  EOT
}
