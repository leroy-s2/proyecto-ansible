# 📋 RESUMEN DEL PROYECTO - Nueva Arquitectura

## 🎯 Cambios Implementados

He adaptado completamente tu proyecto Ansible para la nueva arquitectura. Aquí está el resumen:

---

## ✅ Lo que SE HIZO

### 1. **Integración de Terraform**
- ✅ Creada estructura completa en `terraform/`
- ✅ Provider configurado para VMware ESXi (josenk/esxi)
- ✅ Módulo reutilizable para crear VMs
- ✅ Configuración dinámica de VMs via `vms.tfvars`
- ✅ Outputs para generar inventario de Ansible automáticamente

### 2. **Script Interactivo CLI**
- ✅ `create_vm.sh` - Asistente tipo consola con menú interactivo
- ✅ Permite crear VMs de forma guiada (nombre, tipo, IP, recursos)
- ✅ Aplica configuración con Terraform automáticamente
- ✅ Exporta inventario para Ansible
- ✅ Gestiona VMs (crear, listar, eliminar)

### 3. **Adaptación de Ansible**
- ✅ Actualizado `playbooks/site.yml` - **Eliminada fase de OPNsense**
- ✅ Ahora solo configura: Zentyal → Ubuntu → Windows
- ✅ Actualizado `inventories/production.yml` - OPNsense como pre-existente
- ✅ Playbooks de clientes mantienen su funcionalidad

### 4. **Documentación Completa**
- ✅ `REQUISITOS_ESXI.md` - **Documento maestro de requisitos**
  - Configuración de ESXi paso a paso
  - Instalación manual de OPNsense
  - Subida de ISOs
  - Configuración de red
  - Checklist completo
- ✅ `README.md` actualizado con nueva arquitectura
- ✅ Diagramas actualizados

---

## 📂 Archivos Nuevos Creados

```
proyecto/
├── create_vm.sh                    # ⭐ Script principal para crear VMs
├── REQUISITOS_ESXI.md             # ⭐ Documento de requisitos (LEER PRIMERO)
├── RESUMEN.md                      # ⭐ Este archivo
│
└── terraform/                      # ⭐ TODO NUEVO
    ├── provider.tf                 # Configuración del provider de ESXi
    ├── variables.tf                # Variables globales
    ├── main.tf                     # Configuración principal
    ├── outputs.tf                  # Outputs (IPs, inventario)
    ├── terraform.tfvars.example    # Ejemplo de configuración de ESXi
    ├── vms.tfvars.example          # Ejemplo de VMs a crear
    └── modules/
        └── vm/                     # Módulo para VMs
            ├── main.tf             # Lógica del módulo
            ├── variables.tf        # Variables del módulo
            └── outputs.tf          # Outputs del módulo
```

---

## 📂 Archivos Modificados

```
playbooks/site.yml                  # ✏️ Eliminada fase de OPNsense
inventories/production.yml          # ✏️ OPNsense marcado como pre-existente
README.md                           # ✏️ Actualizado con nueva arquitectura
```

---

## 🔥 Requisitos que DEBES CUMPLIR en ESXi

### 1. **ESXi Básico**
- [ ] ESXi 6.5+ instalado
- [ ] SSH habilitado
- [ ] Credenciales de root disponibles
- [ ] Mínimo 500 GB libres en datastore

### 2. **OPNsense (CRÍTICO)**
- [ ] OPNsense instalado MANUALMENTE en ESXi
- [ ] IP LAN configurada: `192.168.1.1`
- [ ] DHCPv4 activo (rango: 192.168.1.100-200)
- [ ] DNS configurado con forwarding a Zentyal (192.168.1.10)
- [ ] Backup de configuración creado (XML + snapshot)

### 3. **ISOs en Datastore**
Subir a `/vmfs/volumes/datastore1/ISO/`:
- [ ] `zentyal-8.0-amd64.iso` (o tu versión)
- [ ] `ubuntu-22.04.3-desktop-amd64.iso` (o tu versión)
- [ ] `Windows_10_Pro_22H2.iso` (o tu versión)

### 4. **Red**
- [ ] Port Group "VM Network" configurado
- [ ] Tu máquina física conectada a la misma red
- [ ] Tu máquina recibiendo IP de OPNsense (192.168.1.x)

### 5. **Software en Tu Máquina**
- [ ] Terraform instalado
- [ ] Ansible instalado
- [ ] Python 3 instalado

---

## 🚀 Cómo Usar el Nuevo Sistema

### Paso 1: Configurar Credenciales de ESXi

```bash
cd terraform/
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Configura:
```hcl
esxi_hostname = "192.168.1.5"        # IP de tu ESXi
esxi_password = "tu_password_esxi"
datastore     = "datastore1"
iso_datastore_path = "/vmfs/volumes/datastore1/ISO"
```

### Paso 2: Inicializar Terraform

```bash
cd terraform/
terraform init
```

### Paso 3: Crear VMs con el Script Interactivo

```bash
# Desde el directorio raíz
./create_vm.sh
```

**Menú del script:**
1. 🆕 Crear una nueva VM
2. 📋 Ver VMs configuradas
3. 🚀 Aplicar configuración (crear VMs en ESXi)
4. 🗑️ Eliminar una VM
5. 💾 Exportar inventario para Ansible
6. ⚙️ Configurar conexión a ESXi
7. 🚪 Salir

### Ejemplo de Flujo Completo

```bash
# 1. Crear VM Zentyal
./create_vm.sh
> Opción: 1 (Crear VM)
> Nombre: zentyal-server
> Tipo: 1 (Zentyal)
> IP: 192.168.1.10
> Confirmar: s

# 2. Aplicar en ESXi
> Opción: 3 (Aplicar configuración)
# Terraform crea la VM en ESXi

# 3. Instalar Zentyal manualmente
# Conéctate a la VM desde vSphere Client
# Instala el SO desde la ISO montada

# 4. Configurar con Ansible
ansible-playbook -i inventories/production.yml playbooks/zentyal/zentyal_setup.yml
```

---

## 🌐 Nueva Arquitectura de Red

```
Internet
   │
   ▼
[ESXi Host: 192.168.x.x]
   │
   ├─► OPNsense VM (PRE-CONFIGURADO)
   │   • IP LAN: 192.168.1.1
   │   • DHCP: 192.168.1.100-200
   │   • NO gestionado por Ansible
   │   • Backup disponible
   │
   └─► VMs creadas con Terraform
       ├─► Zentyal (192.168.1.10)
       ├─► Ubuntu-01 (192.168.1.101)
       ├─► Ubuntu-02 (192.168.1.102)
       ├─► Windows-01 (192.168.1.151)
       └─► Windows-02 (192.168.1.152)

Tu máquina física (192.168.1.x)
• Recibe DHCP de OPNsense
• Ejecuta Terraform y Ansible
```

---

## 🛠️ Flujo de Trabajo

### Para CREAR infraestructura nueva:

1. **Terraform** crea las VMs vacías en ESXi
2. **Manual**: Instalas el SO desde la ISO
3. **Ansible** configura el SO (usuarios, dominio, software)

### Para GESTIONAR infraestructura existente:

1. **Ansible** re-configura las VMs cuando cambies variables
2. **Terraform** añade/elimina VMs según `vms.tfvars`

---

## 🎯 Diferencias con el Proyecto Anterior

| Aspecto | Antes | Ahora |
|---------|-------|-------|
| **OPNsense** | Gestionado con Ansible | Pre-instalado manualmente |
| **Creación de VMs** | Manual | Terraform (script interactivo) |
| **ISOs** | No especificado | Subidas a ESXi |
| **Documentación** | General | REQUISITOS_ESXI.md detallado |
| **Script helper** | No | create_vm.sh (CLI interactivo) |
| **Inventario Ansible** | Estático | Generado por Terraform |

---

## 📚 Documentos Importantes (Orden de lectura)

1. **`REQUISITOS_ESXI.md`** ⭐⭐⭐ - **LEE ESTO PRIMERO**
   - Todos los requisitos de ESXi
   - Cómo instalar OPNsense manualmente
   - Cómo subir ISOs
   - Checklist completo

2. **`README.md`** - Introducción general
   - Arquitectura actualizada
   - Inicio rápido

3. **`create_vm.sh`** - Script que usarás todo el tiempo
   - Crear VMs
   - Gestionar infraestructura

4. **`docs/SETUP_GUIDE.md`** - Guía paso a paso (si necesitas más detalle)

5. **`docs/ARQUITECTURA.md`** - Diagramas de red

---

## 🔒 Seguridad

### Archivos con datos sensibles:

```bash
# Proteger credenciales
chmod 600 terraform/terraform.tfvars

# NO subir a Git
echo "terraform/terraform.tfvars" >> .gitignore
echo "terraform/vms.tfvars" >> .gitignore
echo "terraform/*.tfstate*" >> .gitignore
```

### Backup de OPNsense

**Siempre** mantén estos backups actualizados:
1. Archivo XML de configuración (desde GUI de OPNsense)
2. Snapshot de la VM en ESXi
3. Backup del disco virtual (.vmdk)

---

## 🐛 Troubleshooting Rápido

### "Terraform no conecta a ESXi"
```bash
# Verificar SSH
ssh root@TU_ESXI_IP
# Si no funciona, habilitar SSH desde GUI de ESXi
```

### "No encuentra ISOs"
```bash
# Verificar que existen
ssh root@TU_ESXI_IP
ls -lh /vmfs/volumes/datastore1/ISO/
```

### "VM no obtiene IP"
- Verifica DHCP en OPNsense: Services > DHCPv4 > LAN
- Verifica que la VM está en "VM Network"
- Reinicia la interfaz de red de la VM

### "Espacio insuficiente en datastore"
```bash
# Ver espacio
ssh root@TU_ESXI_IP
df -h /vmfs/volumes/datastore1/

# Limpiar snapshots viejos
vim-cmd vmsvc/getallvms
vim-cmd vmsvc/snapshot.removeall <VM_ID>
```

---

## ✅ Checklist Final

Antes de empezar, asegúrate de tener:

- [ ] **ESXi funcionando** con SSH habilitado
- [ ] **OPNsense instalado** y sirviendo DHCP
- [ ] **Backup de OPNsense** creado
- [ ] **ISOs subidas** a ESXi (Zentyal, Ubuntu, Windows)
- [ ] **Terraform instalado** en tu máquina
- [ ] **Ansible instalado** en tu máquina
- [ ] **`terraform.tfvars` configurado** con credenciales
- [ ] **`terraform init` ejecutado** sin errores
- [ ] **Tu máquina obteniendo IP** de OPNsense

---

## 🎉 ¡Listo para Empezar!

Si todos los checklist están ✅, ejecuta:

```bash
./create_vm.sh
```

Y empieza a crear tu infraestructura.

---

## 📞 Ayuda Adicional

Si algo no funciona:
1. Consulta `REQUISITOS_ESXI.md` sección Troubleshooting
2. Verifica los logs de Terraform: `terraform apply`
3. Verifica conectividad: `ping 192.168.1.1` (OPNsense)

---

**Fecha de actualización**: 5 de noviembre de 2025  
**Versión del proyecto**: 2.0 - Terraform + ESXi

¡Buena suerte con tu infraestructura! 🚀
