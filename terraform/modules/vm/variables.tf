# ============================================================================
# Módulo para crear VMs en ESXi
# ============================================================================

variable "vm_name" {
  description = "Nombre de la máquina virtual"
  type        = string
}

variable "vm_type" {
  description = "Tipo de VM (zentyal, ubuntu, windows)"
  type        = string
}

variable "esxi_hostname" {
  description = "Hostname del servidor ESXi"
  type        = string
}

variable "network_name" {
  description = "Nombre de la red en ESXi"
  type        = string
}

variable "datastore" {
  description = "Nombre del datastore"
  type        = string
}

variable "iso_path" {
  description = "Ruta completa al archivo ISO"
  type        = string
}

variable "num_cpus" {
  description = "Número de CPUs"
  type        = number
}

variable "memory_mb" {
  description = "Memoria RAM en MB"
  type        = number
}

variable "disk_size_gb" {
  description = "Tamaño del disco en GB"
  type        = number
}

variable "guest_os_type" {
  description = "Tipo de sistema operativo guest"
  type        = string
}

variable "boot_firmware" {
  description = "Firmware de arranque (bios o efi)"
  type        = string
  default     = "bios"
}

variable "ip_address" {
  description = "Dirección IP estática (opcional)"
  type        = string
  default     = ""
}

variable "netmask" {
  description = "Máscara de red"
  type        = string
  default     = "255.255.255.0"
}

variable "gateway" {
  description = "Gateway"
  type        = string
  default     = ""
}

variable "dns_servers" {
  description = "Servidores DNS"
  type        = list(string)
  default     = []
}

variable "power_on" {
  description = "Encender la VM después de crearla"
  type        = bool
  default     = true
}
