resource "esxi_guest" "vm" {
  guest_name = var.vm_name
  
  # Hardware
  numvcpus   = var.num_cpus
  memsize    = var.memory_mb
  
  # Firmware
  boot_firmware = var.boot_firmware
  
  # Disco virtual
  virtual_disks {
    virtual_disk_id = esxi_virtual_disk.disk.id
    slot            = "0:0"
  }
  
  # Configuración de red
  network_interfaces {
    virtual_network = var.network_name
    nic_type        = "vmxnet3"
  }
  
  # ISO para instalación
  boot_disk_type = "thin"
  boot_disk_size = var.disk_size_gb
  
  guest_startup_timeout  = 300
  guest_shutdown_timeout = 60
  
  # Sistema operativo
  guestos = var.guest_os_type
  
  # Opciones de energía
  power = var.power_on ? "on" : "off"
  
  # Notas de la VM
  notes = "VM creada con Terraform - Tipo: ${var.vm_type} - Fecha: ${timestamp()}"
  
  # Configuración de CD-ROM con ISO
  ovf_properties_timer = 30
  
  # Archivos ISO
  ovf_source = var.iso_path
}

# Disco virtual
resource "esxi_virtual_disk" "disk" {
  virtual_disk_disk_store = var.datastore
  virtual_disk_dir        = var.vm_name
  virtual_disk_size       = var.disk_size_gb
  virtual_disk_type       = "thin"
}

# Agregar CD-ROM con ISO
resource "esxi_guest" "vm_with_iso" {
  count = var.iso_path != "" ? 1 : 0
  
  guest_name = "${var.vm_name}_temp"
  
  depends_on = [esxi_guest.vm]
  
  # Esta es una configuración temporal para montar la ISO
  # En la práctica, necesitarás conectar la ISO manualmente
  # o usar las herramientas de ESXi
}
