# ============================================================================
# Variables de conexión a ESXi
# ============================================================================

variable "esxi_hostname" {
  description = "Hostname o IP del servidor ESXi"
  type        = string
}

variable "esxi_hostport" {
  description = "Puerto SSH del servidor ESXi"
  type        = number
  default     = 22
}

variable "esxi_username" {
  description = "Usuario para conectar a ESXi (generalmente 'root')"
  type        = string
  default     = "root"
}

variable "esxi_password" {
  description = "Contraseña del usuario ESXi"
  type        = string
  sensitive   = true
}

# ============================================================================
# Variables de red
# ============================================================================

variable "network_name" {
  description = "Nombre de la red/port group en ESXi"
  type        = string
  default     = "VM Network"
}

variable "domain_name" {
  description = "Nombre del dominio"
  type        = string
  default     = "gamecenter.lan"
}

variable "dns_servers" {
  description = "Servidores DNS"
  type        = list(string)
  default     = ["192.168.1.10"]  # Zentyal
}

variable "gateway" {
  description = "Gateway de la red"
  type        = string
  default     = "192.168.1.1"  # OPNsense
}

# ============================================================================
# Variables de almacenamiento
# ============================================================================

variable "datastore" {
  description = "Nombre del datastore en ESXi"
  type        = string
  default     = "datastore1"
}

variable "iso_datastore_path" {
  description = "Ruta del datastore donde están las ISOs"
  type        = string
  default     = "/vmfs/volumes/datastore1/Silva_iso"
}

# ============================================================================
# Plantillas de ISOs disponibles
# ============================================================================

variable "iso_files" {
  description = "Mapeo de tipos de VM a archivos ISO"
  type        = map(string)
  default = {
    zentyal  = "zentyal-8.0-development-amd64.iso"
    ubuntu   = "ubuntu-22.04.3-desktop-amd64.iso"    # Ajusta según tu ISO
    windows  = "Windows-x2_Vivantic.ISO"             # Ajusta según tu ISO
  }
}

# ============================================================================
# Configuraciones de VM por defecto
# ============================================================================

variable "vm_defaults" {
  description = "Configuración por defecto para cada tipo de VM"
  type = map(object({
    num_cpus          = number
    memory_mb         = number
    disk_size_gb      = number
    guest_os_type     = string
    boot_firmware     = string
  }))
  default = {
    zentyal = {
      num_cpus      = 2
      memory_mb     = 4096
      disk_size_gb  = 100
      guest_os_type = "ubuntu-64"
      boot_firmware = "bios"
    }
    ubuntu = {
      num_cpus      = 2
      memory_mb     = 4096
      disk_size_gb  = 80
      guest_os_type = "ubuntu-64"
      boot_firmware = "bios"
    }
    windows = {
      num_cpus      = 2
      memory_mb     = 4096
      disk_size_gb  = 80
      guest_os_type = "windows9-64"
      boot_firmware = "bios"
    }
  }
}

# ============================================================================
# VMs a crear (definidas en vms.tfvars)
# ============================================================================

variable "vms" {
  description = "Mapa de VMs a crear"
  type = map(object({
    type         = string
    ip_address   = optional(string)
    num_cpus     = optional(number)
    memory_mb    = optional(number)
    disk_size_gb = optional(number)
    guest_os_type = optional(string)
    boot_firmware = optional(string)
    power_on     = optional(bool)
  }))
  default = {}
}
