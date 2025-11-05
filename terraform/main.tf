# ============================================================================
# Main Terraform configuration - VMs dinámicas
# ============================================================================
# Este archivo usa el módulo de VM para crear máquinas según vms.tfvars

# Instancia dinámica de VMs basada en el archivo vms.tfvars
module "vms" {
  source   = "./modules/vm"
  for_each = var.vms

  vm_name      = each.key
  vm_type      = each.value.type
  esxi_hostname = var.esxi_hostname
  network_name = var.network_name
  datastore    = var.datastore

  # Usar configuración por defecto o personalizada
  num_cpus     = lookup(each.value, "num_cpus", var.vm_defaults[each.value.type].num_cpus)
  memory_mb    = lookup(each.value, "memory_mb", var.vm_defaults[each.value.type].memory_mb)
  disk_size_gb = lookup(each.value, "disk_size_gb", var.vm_defaults[each.value.type].disk_size_gb)
  guest_os_type = lookup(each.value, "guest_os_type", var.vm_defaults[each.value.type].guest_os_type)
  boot_firmware = lookup(each.value, "boot_firmware", var.vm_defaults[each.value.type].boot_firmware)

  # ISO path
  iso_path = "${var.iso_datastore_path}/${var.iso_files[each.value.type]}"

  # Configuración de red
  ip_address  = lookup(each.value, "ip_address", "")
  gateway     = var.gateway
  dns_servers = var.dns_servers

  # Encender la VM
  power_on = lookup(each.value, "power_on", true)
}
