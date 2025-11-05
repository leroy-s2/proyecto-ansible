# 📋 Requisitos y Configuración de ESXi

Este documento detalla todos los requisitos y configuraciones necesarias en VMware ESXi para que el proyecto funcione correctamente.

---

## 📊 Resumen de la Nueva Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                    Tu Máquina Física                        │
│                  (Recibe DHCP de OPNsense)                  │
│                                                             │
│  • IP: 192.168.1.x (asignada por OPNsense)                 │
│  • Corre Ansible + Terraform                                │
│  • Gestiona toda la infraestructura                         │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          │ Ethernet
                          │
┌─────────────────────────▼───────────────────────────────────┐
│                    VMware ESXi Server                       │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  OPNsense (PRE-CONFIGURADO - NO SE CREA CON ANSIBLE) │ │
│  │  • IP LAN: 192.168.1.1                                │ │
│  │  • DHCPv4: 192.168.1.100-192.168.1.200                │ │
│  │  • DHCPv6: fd00:10::1000 - fd00:10::2000             │ │
│  │  • DNS: Forwarding a Zentyal                          │ │
│  │  • Backup disponible en datastore                     │ │
│  └───────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │  VMs Creadas con Terraform (create_vm.sh)            │ │
│  ├───────────────────────────────────────────────────────┤ │
│  │  • Zentyal Server (192.168.1.10)                     │ │
│  │  • Ubuntu Clients (192.168.1.100+)                   │ │
│  │  • Windows Clients (192.168.1.150+)                  │ │
│  └───────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## ✅ Requisitos Previos en ESXi

### 1. Hardware y Software

| Requisito | Especificación |
|-----------|----------------|
| **ESXi Version** | 6.5 o superior (recomendado 7.x o 8.x) |
| **CPU** | Intel VT-x o AMD-V habilitado |
| **RAM** | Mínimo 16 GB (recomendado 32 GB o más) |
| **Almacenamiento** | Mínimo 500 GB libre |
| **Red** | Mínimo 1 NIC física conectada |

### 2. Acceso SSH en ESXi

El provider de Terraform para ESXi requiere acceso SSH:

```bash
# Desde la consola web de ESXi o vSphere Client:
# 1. Ve a Host > Actions > Services > Enable Secure Shell (SSH)
# 2. Ve a Host > Actions > Services > TSM-SSH > Policy > Start and stop with host
```

O desde la consola de ESXi (Alt+F1):

```bash
# Habilitar SSH
/etc/init.d/SSH start
chkconfig SSH on
```

### 3. Credenciales de Root

Necesitarás las credenciales del usuario `root` de ESXi:

- **Usuario**: `root`
- **Contraseña**: (la que configuraste al instalar ESXi)

⚠️ **IMPORTANTE**: Guarda estas credenciales de forma segura.

---

## 🗂️ Configuración de Almacenamiento

### Estructura de Directorios en Datastore

Verifica o crea la siguiente estructura en tu datastore:

```
/vmfs/volumes/datastore1/
├── Silva_iso/                    # ✅ Tu carpeta de ISOs (ya existe)
│   ├── zentyal-8.0-development-amd64.iso
│   ├── OPNsense-25.7.iso
│   ├── Windows-x2_Vivantic.ISO
│   ├── key_publica.txt
│   └── [otras ISOs de Ubuntu si las tienes]
│
├── OPNsense/                     # VM de OPNsense pre-configurada
│   ├── OPNsense.vmx
│   ├── OPNsense.vmdk
│   └── OPNsense-backup.vmdk     # Backup del disco
│
├── S-OPNsense-Rou/              # ✅ Tu carpeta (ya existe)
├── DI-Windows11/                 # ✅ Tu carpeta (ya existe)
├── S-Ubuntu/                     # ✅ Tu carpeta (ya existe)
├── S-windows 11 pro/             # ✅ Tu carpeta (ya existe)
├── S-zentyal-Server/             # ✅ Tu carpeta (ya existe)
└── VMs/                          # Nuevas VMs creadas con Terraform
    ├── zentyal-server/
    ├── ubuntu-client-01/
    └── windows-client-01/
```

**Nota:** Veo que ya tienes una estructura organizada. Terraform usará `Silva_iso/` para las ISOs.

### Verificar ISOs en ESXi

**✅ Ya tienes ISOs subidas en `Silva_iso/`**

Verifica que están disponibles:

```bash
# Conectar a ESXi vía SSH
ssh root@TU_ESXI_IP

# Verificar ISOs existentes
ls -lh /vmfs/volumes/datastore1/Silva_iso/

# Salida esperada:
# zentyal-8.0-development-amd64.iso
# OPNsense-25.7.iso
# Windows-x2_Vivantic.ISO
# key_publica.txt
```

**Si necesitas subir más ISOs:**

**Opción 1: Via Web UI (vSphere Client)**

1. Accede a la web de ESXi: `https://TU_ESXI_IP`
2. Ve a `Storage` > `datastore1` > `Datastore browser`
3. Navega a `Silva_iso/`
4. Click en `Upload` y sube archivos ISO adicionales (ej: Ubuntu)

**Opción 2: Via SCP (Linux/Mac)**

```bash
# Subir ISO de Ubuntu (ejemplo)
scp ubuntu-22.04.3-desktop-amd64.iso root@TU_ESXI_IP:/vmfs/volumes/datastore1/Silva_iso/
```

**Opción 3: Via WinSCP (Windows)**

1. Descarga WinSCP: https://winscp.net
2. Conecta a tu ESXi con las credenciales de root
3. Navega a `/vmfs/volumes/datastore1/Silva_iso/`
4. Arrastra y suelta los archivos ISO

---

## 🌐 Configuración de Red en ESXi

### Port Groups / Virtual Networks

Debes tener configurado al menos un **Port Group** (red virtual):

```
Nombre: VM Network
VLAN: Ninguna (o tu VLAN específica)
Promiscuous Mode: Reject (default)
```

**Verificar/Crear Port Group:**

1. Ve a `Networking` en vSphere Client
2. Selecciona tu vSwitch (generalmente `vSwitch0`)
3. Verifica que existe `VM Network`
4. Si no existe, créalo:
   - Click en `Add port group`
   - Nombre: `VM Network`
   - VLAN ID: 0 (sin VLAN)

---

## 🔥 Configuración de OPNsense (PRE-REQUISITO)

### Instalación Manual de OPNsense

OPNsense **NO se crea** con Ansible/Terraform. Debes instalarlo manualmente en ESXi:

#### Pasos:

1. **Descargar ISO de OPNsense**
   - URL: https://opnsense.org/download/
   - Versión recomendada: 24.x o superior

2. **Crear VM en ESXi**
   ```
   Nombre: OPNsense
   Guest OS: FreeBSD 13 or later (64-bit)
   CPU: 2 cores
   RAM: 2 GB
   Disco: 20 GB (thin provision)
   NICs: 2
     - Network adapter 1: VM Network (LAN)
     - Network adapter 2: VM Network (WAN) o tu red externa
   ```

3. **Instalar OPNsense**
   - Monta la ISO de OPNsense
   - Arranca la VM
   - Sigue el asistente de instalación
   - Configura interfaces:
     - WAN: em0 (o tu primer NIC)
     - LAN: em1 (o tu segundo NIC)

4. **Configuración Básica de OPNsense**
   
   Desde la consola de OPNsense:
   
   ```
   2) Set interface IP address
   
   LAN (em1):
   - IP: 192.168.1.1
   - Subnet: 24 (255.255.255.0)
   - Gateway: (dejar vacío)
   - DHCPv4: Habilitar (192.168.1.100 - 192.168.1.200)
   ```

5. **Configuración Web de OPNsense**

   Accede desde tu máquina física: `https://192.168.1.1`
   
   Usuario: `root`  
   Contraseña: `opnsense`

   **Configuraciones obligatorias:**

   - **System > Settings > General**
     - Hostname: `opnsense`
     - Domain: `gamecenter.lan`
     - DNS Servers: `8.8.8.8` (temporalmente)

   - **Services > DHCPv4 > [LAN]**
     - Enable: ✅
     - Range: `192.168.1.100` - `192.168.1.200`
     - DNS Servers: `192.168.1.10` (Zentyal)
     - Domain: `gamecenter.lan`

   - **Services > DHCPv6 > [LAN]** (si usas IPv6)
     - Enable: ✅
     - Range: `fd00:10::1000` - `fd00:10::2000`

   - **Services > Unbound DNS**
     - Enable: ✅
     - Register DHCP leases: ✅
     - Forward domain: `gamecenter.lan` → `192.168.1.10`

6. **Crear Backup**

   - **System > Configuration > Backups**
   - Click en `Download configuration`
   - Guarda el archivo XML en un lugar seguro

   También haz snapshot de la VM desde ESXi:
   
   ```
   VM > Actions > Snapshots > Take snapshot
   Nombre: "OPNsense-Configurado"
   ```

---

## 🔌 Configuración de Red de Tu Máquina Física

Tu máquina física debe estar en la misma red que las VMs:

### Configuración Esperada:

```
IP: 192.168.1.x (asignada por DHCP de OPNsense)
Máscara: 255.255.255.0
Gateway: 192.168.1.1 (OPNsense)
DNS: 192.168.1.1 (OPNsense)
```

### Verificar Conectividad:

```bash
# Ping a OPNsense
ping 192.168.1.1

# Ping a ESXi
ping TU_IP_ESXI

# Verificar resolución DNS
nslookup gamecenter.lan 192.168.1.1
```

---

## 📦 Software Necesario en Tu Máquina Física

### 1. Terraform

```bash
# Linux (Ubuntu/Debian)
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# macOS
brew install terraform

# Windows
choco install terraform
```

### 2. Ansible

```bash
# Linux
sudo apt install ansible

# macOS
brew install ansible

# Windows (WSL)
pip3 install ansible
```

### 3. Provider de Terraform para ESXi

Se instalará automáticamente cuando ejecutes `terraform init`, pero verifica:

```bash
cd terraform/
terraform init
```

---

## 🎯 Configuración Inicial del Proyecto

### 1. Clonar/Configurar el Proyecto

```bash
cd ~/Proyectos/ansible-OPNsense-Zentyal-Clients
```

### 2. Configurar Terraform

```bash
cd terraform/

# Copiar archivo de ejemplo
cp terraform.tfvars.example terraform.tfvars

# Editar con tus valores
nano terraform.tfvars
```

Contenido de `terraform.tfvars`:

```hcl
esxi_hostname      = "192.168.1.5"          # IP de tu ESXi
esxi_hostport      = 22
esxi_username      = "root"
esxi_password      = "TU_PASSWORD_ESXI"
datastore          = "datastore1"
iso_datastore_path = "/vmfs/volumes/datastore1/ISO"
network_name       = "VM Network"
gateway            = "192.168.1.1"
dns_servers        = ["192.168.1.10"]
domain_name        = "gamecenter.lan"

iso_files = {
  zentyal  = "zentyal-8.0-amd64.iso"
  ubuntu   = "ubuntu-22.04.3-desktop-amd64.iso"
  windows  = "Windows_10_Pro_22H2.iso"
}
```

### 3. Inicializar Terraform

```bash
terraform init
```

### 4. Probar Conectividad

```bash
# Verificar que Terraform puede conectarse a ESXi
terraform plan
```

---

## 🚀 Uso del Sistema

### Crear VMs con el Script Interactivo

```bash
# Desde el directorio raíz del proyecto
./create_vm.sh
```

Opciones disponibles:
1. Crear nueva VM (asistente interactivo)
2. Ver VMs configuradas
3. Aplicar configuración (crear en ESXi)
4. Eliminar VM
5. Exportar inventario para Ansible

### Flujo de Trabajo Típico

1. **Crear VM con Terraform**
   ```bash
   ./create_vm.sh
   # Selecciona: 1) Crear nueva VM
   # Define: nombre, tipo (zentyal/ubuntu/windows), IP, recursos
   # Selecciona: 3) Aplicar configuración
   ```

2. **Instalar SO Manualmente**
   - Conéctate a la VM desde vSphere Client
   - Instala el sistema operativo
   - Configura red según la IP asignada

3. **Configurar con Ansible**
   ```bash
   # Agregar la VM al inventario
   nano inventories/production.yml
   
   # Ejecutar playbook específico
   ansible-playbook -i inventories/production.yml playbooks/zentyal/zentyal_setup.yml
   ```

---

## 🔒 Seguridad

### Permisos de Archivos Sensibles

```bash
# Proteger archivo de credenciales de Terraform
chmod 600 terraform/terraform.tfvars

# Proteger credenciales de Ansible (si usas)
chmod 600 ~/.opnsense/api_credentials.txt
```

### Firewall en ESXi

Por defecto, ESXi tiene firewall habilitado. Asegúrate de permitir SSH:

```bash
# Desde SSH en ESXi
esxcli network firewall ruleset set --ruleset-id=sshServer --enabled=true
```

---

## 📊 Recursos Recomendados por Tipo de VM

| Tipo | CPUs | RAM | Disco | Comentarios |
|------|------|-----|-------|-------------|
| **OPNsense** | 2 | 2 GB | 20 GB | Pre-configurado manualmente |
| **Zentyal** | 2-4 | 4-8 GB | 100 GB | Servidor AD + DNS |
| **Ubuntu Desktop** | 2 | 4 GB | 80 GB | Cliente de dominio |
| **Ubuntu Server** | 2 | 2 GB | 40 GB | Servicios adicionales |
| **Windows 10/11** | 2 | 4 GB | 80 GB | Cliente de dominio |

---

## 🐛 Troubleshooting

### Problema: Terraform no puede conectarse a ESXi

**Solución:**
```bash
# Verificar SSH está habilitado en ESXi
ssh root@TU_ESXI_IP

# Verificar firewall
esxcli network firewall ruleset list | grep ssh
```

### Problema: ISOs no se encuentran

**Solución:**
```bash
# Verificar que existen
ssh root@TU_ESXI_IP
ls -lh /vmfs/volumes/datastore1/ISO/

# Verificar rutas en terraform.tfvars
cat terraform/terraform.tfvars | grep iso
```

### Problema: VMs no obtienen IP de OPNsense

**Solución:**
- Verifica que OPNsense tiene DHCP habilitado
- Verifica que la VM está en la red correcta (`VM Network`)
- Reinicia el servicio DHCP en OPNsense

### Problema: No hay espacio en datastore

**Solución:**
```bash
# Ver espacio disponible
ssh root@TU_ESXI_IP
df -h /vmfs/volumes/datastore1/

# Limpiar snapshots viejos
vim-cmd vmsvc/getallvms
vim-cmd vmsvc/snapshot.removeall VM_ID
```

---

## 📚 Referencias

- **ESXi**: https://www.vmware.com/products/esxi-and-esx.html
- **Terraform ESXi Provider**: https://registry.terraform.io/providers/josenk/esxi/latest/docs
- **OPNsense**: https://docs.opnsense.org/
- **Zentyal**: https://doc.zentyal.org/

---

## ✅ Checklist de Requisitos

Marca con ✅ cuando completes cada requisito:

- [ ] ESXi 6.5+ instalado y funcionando
- [ ] SSH habilitado en ESXi
- [ ] Credenciales de root de ESXi disponibles
- [ ] Datastore con mínimo 500 GB libres
- [ ] Carpeta `ISO/` creada en datastore
- [ ] ISOs subidas a ESXi (Zentyal, Ubuntu, Windows)
- [ ] OPNsense instalado y configurado manualmente
- [ ] OPNsense sirviendo DHCP (192.168.1.100-200)
- [ ] Backup de OPNsense creado
- [ ] Port Group "VM Network" configurado
- [ ] Tu máquina física recibe IP de OPNsense
- [ ] Terraform instalado en tu máquina
- [ ] Ansible instalado en tu máquina
- [ ] Archivo `terraform.tfvars` configurado
- [ ] `terraform init` ejecutado exitosamente
- [ ] Conectividad verificada: tu máquina ↔ ESXi ↔ OPNsense

---

**¡Cuando tengas todos los ✅, estarás listo para crear VMs con `./create_vm.sh`!** 🎉
