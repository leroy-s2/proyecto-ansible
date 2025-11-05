# 🏗️ Terraform - Gestión de VMs en ESXi

Este directorio contiene la configuración de Terraform para crear y gestionar máquinas virtuales en VMware ESXi.

---

## 📂 Estructura

```
terraform/
├── provider.tf                # Configuración del provider de ESXi
├── variables.tf               # Variables globales
├── main.tf                    # Configuración principal
├── outputs.tf                 # Outputs (IPs, inventario Ansible)
├── terraform.tfvars.example   # 📋 Ejemplo de configuración de ESXi
├── vms.tfvars.example         # 📋 Ejemplo de VMs a crear
└── modules/
    └── vm/                    # Módulo reutilizable para VMs
```

---

## 🚀 Inicio Rápido

### 1. Configurar Credenciales de ESXi

```bash
# Copiar archivo de ejemplo
cp terraform.tfvars.example terraform.tfvars

# Editar con tus valores
nano terraform.tfvars
```

**Contenido mínimo requerido:**

```hcl
esxi_hostname      = "192.168.1.5"        # IP de tu ESXi
esxi_username      = "root"
esxi_password      = "TU_PASSWORD_AQUI"   # ⚠️ NO COMPARTIR
datastore          = "datastore1"
iso_datastore_path = "/vmfs/volumes/datastore1/ISO"
```

### 2. Inicializar Terraform

```bash
terraform init
```

Esto descargará el provider de ESXi automáticamente.

### 3. Usar el Script Interactivo (Recomendado)

```bash
# Desde el directorio raíz del proyecto
cd ..
./create_vm.sh
```

El script te guiará para crear VMs de forma interactiva.

---

## 🔧 Uso Manual de Terraform

### Crear VMs Manualmente

Si prefieres no usar el script interactivo:

```bash
# 1. Crear archivo de VMs
cp vms.tfvars.example vms.tfvars
nano vms.tfvars

# 2. Definir tus VMs
# Ejemplo:
# vms = {
#   "zentyal-server" = {
#     type        = "zentyal"
#     ip_address  = "192.168.1.10"
#   }
# }

# 3. Planear cambios
terraform plan -var-file=terraform.tfvars -var-file=vms.tfvars

# 4. Aplicar
terraform apply -var-file=terraform.tfvars -var-file=vms.tfvars
```

### Ver Estado Actual

```bash
# Ver todas las VMs creadas
terraform show

# Ver solo outputs
terraform output

# Ver inventario para Ansible
terraform output ansible_inventory_snippet
```

### Destruir VMs

```bash
# Destruir UNA VM específica
terraform destroy -var-file=terraform.tfvars -var-file=vms.tfvars -target=module.vms[\"nombre-vm\"]

# Destruir TODAS las VMs
terraform destroy -var-file=terraform.tfvars -var-file=vms.tfvars
```

---

## 📋 Tipos de VM Disponibles

| Tipo | CPUs | RAM | Disco | SO |
|------|------|-----|-------|-----|
| `zentyal` | 2 | 4 GB | 100 GB | Ubuntu Server + Zentyal |
| `ubuntu` | 2 | 4 GB | 80 GB | Ubuntu Desktop/Server |
| `windows` | 2 | 4 GB | 80 GB | Windows 10/11 |

Puedes personalizar recursos por VM en `vms.tfvars`.

---

## 🌐 Variables Importantes

### En `terraform.tfvars`

| Variable | Descripción | Ejemplo |
|----------|-------------|---------|
| `esxi_hostname` | IP o hostname de ESXi | `192.168.1.5` |
| `esxi_username` | Usuario de ESXi | `root` |
| `esxi_password` | Contraseña (⚠️ sensible) | `tu_password` |
| `datastore` | Nombre del datastore | `datastore1` |
| `iso_datastore_path` | Ruta de ISOs en datastore | `/vmfs/volumes/datastore1/ISO` |
| `network_name` | Nombre del port group | `VM Network` |
| `gateway` | Gateway de la red | `192.168.1.1` |
| `dns_servers` | Servidores DNS | `["192.168.1.10"]` |

### En `vms.tfvars`

Define las VMs a crear:

```hcl
vms = {
  "nombre-vm" = {
    type         = "zentyal"  # zentyal, ubuntu, windows
    ip_address   = "192.168.1.10"  # opcional (DHCP si no se especifica)
    num_cpus     = 2          # opcional (usa default del tipo)
    memory_mb    = 4096       # opcional (usa default del tipo)
    disk_size_gb = 100        # opcional (usa default del tipo)
  }
}
```

---

## 🔒 Seguridad

### Proteger Archivos Sensibles

```bash
# Cambiar permisos
chmod 600 terraform.tfvars
chmod 600 vms.tfvars

# Ya están en .gitignore, pero verifica:
cat ../.gitignore | grep terraform
```

### NO subas a Git:
- ❌ `terraform.tfvars` (contiene contraseñas)
- ❌ `vms.tfvars` (puede contener info sensible)
- ❌ `*.tfstate` (estado de Terraform)
- ❌ `.terraform/` (caché de providers)

---

## 🐛 Troubleshooting

### Error: "Failed to connect to ESXi"

```bash
# Verificar SSH está habilitado en ESXi
ssh root@TU_ESXI_IP

# Si no funciona, habilitar desde la GUI de ESXi:
# Host > Manage > Services > SSH > Start
```

### Error: "No such file or directory: ISO"

```bash
# Verificar que las ISOs existen
ssh root@TU_ESXI_IP
ls -lh /vmfs/volumes/datastore1/ISO/

# Verificar rutas en terraform.tfvars
cat terraform.tfvars | grep iso
```

### Error: "Insufficient disk space"

```bash
# Ver espacio disponible
ssh root@TU_ESXI_IP
df -h /vmfs/volumes/datastore1/
```

### Terraform está "locked"

```bash
# Si Terraform se quedó bloqueado por un error anterior
rm -f .terraform.tfstate.lock.info

# O desde otro terminal, mata el proceso de terraform
```

---

## 📚 Documentación Adicional

- **Provider ESXi**: https://registry.terraform.io/providers/josenk/esxi/latest/docs
- **Terraform**: https://www.terraform.io/docs
- **Requisitos del proyecto**: `../REQUISITOS_ESXI.md`

---

## 🎯 Workflow Recomendado

### Primera Vez

1. ✅ Leer `REQUISITOS_ESXI.md`
2. ✅ Configurar `terraform.tfvars`
3. ✅ Ejecutar `terraform init`
4. ✅ Usar `../create_vm.sh` para crear VMs

### Día a Día

```bash
# Crear nueva VM
../create_vm.sh

# Ver estado
terraform show

# Exportar inventario para Ansible
terraform output ansible_inventory_snippet > ../inventories/terraform_vms.yml
```

---

## 📝 Notas Importantes

1. **OPNsense NO se crea con Terraform** - Debe estar pre-instalado
2. **Las ISOs deben estar en ESXi** - Subirlas antes de crear VMs
3. **Instalación del SO es manual** - Terraform solo crea la VM vacía
4. **Ansible configura después** - Una vez instalado el SO

---

¿Necesitas ayuda? Consulta `../REQUISITOS_ESXI.md` o `../RESUMEN_PROYECTO.md`
