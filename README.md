# 🏰 Infraestructura gamecenter.lan con Ansible

Proyecto de automatización completa para una infraestructura de red con OPNsense, Zentyal (Active Directory + DNS) y clientes Ubuntu/Windows.

---

## 📊 Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                       INTERNET                              │
│                     (IPv4 + IPv6)                           │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
              ┌──────────────────────┐
              │  OPNsense Router     │
              │  192.168.1.1         │
              │  fd00:10::1          │
              │                      │
              │  - DHCPv6 (Kea)      │
              │  - DNS (Unbound)     │
              │  - DNS64             │
              │  - Router Adverts    │
              └──────────┬───────────┘
                         │
        ┌────────────────┴─────────────────┐
        │          LAN (192.168.1.0/24)    │
        │          IPv6 (fd00:10::/64)     │
        └─┬────────────┬──────────────┬────┘
          │            │              │
          ▼            ▼              ▼
    ┌─────────┐  ┌──────────┐  ┌──────────┐
    │ Zentyal │  │  Ubuntu  │  │ Windows  │
    │ Server  │  │ Clients  │  │ Clients  │
    │         │  │          │  │          │
    │ - AD DC │  │ - Domain │  │ - Domain │
    │ - DNS   │  │   Member │  │   Member │
    │ - DHCP* │  │          │  │          │
    └─────────┘  └──────────┘  └──────────┘
     .10           .100+          .150+
```

---

## 📁 Estructura del Proyecto

```
ansible-opnsense/
├── README.md                      # Este archivo
├── ansible.cfg                    # Configuración de Ansible
├── check_requirements.sh          # ⭐ Script de verificación de requisitos
├── setup.sh                       # Script de setup automático
│
├── docs/                          # 📚 Documentación
│   ├── README.md                  # Índice de documentación
│   ├── README_CONFIGURACION.md    # Guía de inicio rápido
│   ├── SETUP_GUIDE.md             # Guía completa
│   ├── COMMANDS.md                # Referencia de comandos
│   ├── ARQUITECTURA.md            # Diagramas detallados
│   ├── CONFIGURE_CLIENTS.md       # ⭐ Documentación clientes (Dominio + Veyon)
│   └── QUICKSTART_CLIENTS.md      # ⭐ Guía rápida para clientes
│
├── inventories/                   # 🗂️ Inventarios
│   ├── production.yml             # Inventario principal (OPNsense, Zentyal, Clientes)
│   └── clients_example.yml        # ⭐ Ejemplo de inventario para clientes
│
├── playbooks/                     # 📜 Playbooks de Ansible
│   ├── site.yml                   # Playbook maestro (ejecuta todo)
│   ├── configure_clients.yml      # ⭐ Configurar clientes (Dominio + Veyon)
│   ├── opnsense/                  # Playbooks de OPNsense
│   │   ├── opnsense.yml           # Configuración principal
│   │   └── test_connection.yml    # Test de conectividad
│   ├── zentyal/                   # Playbooks de Zentyal
│   │   └── zentyal_setup.yml      # Configuración de Zentyal (AD + DNS)
│   ├── clients/                   # Playbooks de clientes
│   │   ├── ubuntu_setup.yml       # Configuración de Ubuntu
│   │   └── windows_setup.yml      # Configuración de Windows
│   └── templates/                 # Templates Jinja2
│       └── resolv.conf.j2         # Template DNS para Ubuntu
│
├── group_vars/                    # 🔧 Variables por grupos
│   ├── opnsense/                  # Variables de OPNsense
│   │   ├── all.yml                # Interfaces y configuración general
│   │   ├── dhcp.yml               # DHCPv6 (Kea)
│   │   └── dns.yml                # Unbound DNS
│   ├── zentyal/                   # Variables de Zentyal
│   │   └── all.yml                # AD, DNS, usuarios, grupos, shares
│   └── clients/                   # Variables de clientes
│       ├── ubuntu.yml             # Configuración de Ubuntu
│       └── windows.yml            # Configuración de Windows
│
├── host_vars/                     # 🖥️ Variables por host (vacío por ahora)
├── roles/                         # 🎭 Roles de Ansible (para futuro)
│
└── plugins/                       # 🔌 Plugins de la colección oxlorg.opnsense
    ├── modules/                   # Módulos de Ansible
    └── module_utils/              # Utilidades
```

---

## 🚀 Inicio Rápido

### Requisitos previos

1. **Python 3** y **Ansible** instalados
2. Colección **oxlorg.opnsense** instalada
3. Credenciales de API de OPNsense configuradas

### Setup automático (recomendado)

```bash
./setup.sh
```

Este script instalará todas las dependencias y configurará las credenciales.

### Setup manual

```bash
# 1. Instalar dependencias
pip3 install httpx ansible

# 2. Instalar colección de OPNsense
ansible-galaxy collection install oxlorg.opnsense

# 3. Configurar credenciales de API
mkdir -p ~/.opnsense
echo "tu_api_key tu_api_secret" > ~/.opnsense/api_credentials.txt
chmod 600 ~/.opnsense/api_credentials.txt

# 4. Editar el inventario
nano inventories/production.yml
# Ajusta las IPs y credenciales
```

---

## 📖 Uso

### Configurar toda la infraestructura

```bash
# Ejecutar TODO (OPNsense + Zentyal + Clientes)
ansible-playbook -i inventories/production.yml playbooks/site.yml

# Modo check (ver qué cambiaría)
ansible-playbook -i inventories/production.yml playbooks/site.yml --check
```

### Configurar solo componentes específicos

```bash
# Solo OPNsense
ansible-playbook -i inventories/production.yml playbooks/opnsense/opnsense.yml

# Solo Zentyal
ansible-playbook -i inventories/production.yml playbooks/zentyal/zentyal_setup.yml

# Solo clientes Ubuntu
ansible-playbook -i inventories/production.yml playbooks/clients/ubuntu_setup.yml

# Solo clientes Windows
ansible-playbook -i inventories/production.yml playbooks/clients/windows_setup.yml

# ⭐ Configurar clientes (Unir al Dominio + Instalar Veyon)
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml
```

### Usar tags para tareas específicas

```bash
# Solo instalar paquetes en OPNsense
ansible-playbook -i inventories/production.yml playbooks/site.yml --tags packages

# Solo configurar DNS
ansible-playbook -i inventories/production.yml playbooks/site.yml --tags dns

# Solo configurar infraestructura (OPNsense + Zentyal)
ansible-playbook -i inventories/production.yml playbooks/site.yml --tags infrastructure

# Solo configurar clientes
ansible-playbook -i inventories/production.yml playbooks/site.yml --tags clients
```

---

## 🎯 Componentes

### 1️⃣ OPNsense (Router/Firewall)

**IP:** `192.168.1.1` (IPv4) + `fd00:10::1` (IPv6)

**Servicios configurados:**
- ✅ DHCPv6 (Kea) - Rango: `fd00:10::1000` - `fd00:10::2000`
- ✅ DNS (Unbound) con DNS64
- ✅ Forwarding DNS: `gamecenter.lan` → `192.168.1.10` (Zentyal)
- ⚠️ Router Advertisements (configurar manualmente en GUI)

**Configuración:** `group_vars/opnsense/`

### 2️⃣ Zentyal (Active Directory + DNS)

**IP:** `192.168.1.10`

**Servicios configurados:**
- ✅ Active Directory Domain Controller
- ✅ Servidor DNS autoritativo para `gamecenter.lan`
- ✅ Gestión de usuarios y grupos
- ✅ Compartidos de red (shares)
- ✅ Backup automático

**Configuración:** `group_vars/zentyal/`

**Acceso GUI:** `https://192.168.1.10:8443`

### 3️⃣ Clientes Ubuntu

**Configuración:**
- ✅ Unión al dominio `gamecenter.lan`
- ✅ Software base instalado
- ✅ Firewall (UFW) configurado
- ✅ Actualizaciones automáticas

**Configuración:** `group_vars/clients/ubuntu.yml`

### 4️⃣ Clientes Windows

**Configuración:**
- ✅ Unión al dominio `gamecenter.lan`
- ✅ Software instalado vía Chocolatey
- ✅ Remote Desktop habilitado
- ✅ Windows Update configurado
- ✅ Unidades de red mapeadas

**Configuración:** `group_vars/clients/windows.yml`

### ⭐ 5️⃣ Configuración de Clientes (Dominio + Veyon)

**Playbook:** `playbooks/configure_clients.yml`

Este playbook automatiza:
- ✅ Unión al dominio Active Directory `gamecenter.lan`
- ✅ Instalación y configuración de **Veyon** (software de monitoreo)
- ✅ Configuración DNS para apuntar a Zentyal
- ✅ Configuración de home directories (Ubuntu)
- ✅ Configuración de firewall para Veyon

**Requisitos previos:**
- `gamecenter.key` - Clave pública de Veyon
- `Veyon-4.9.7-win64.msi` - Instalador de Veyon para Windows
- WinRM habilitado en clientes Windows

**Inicio rápido:**
```bash
# 1. Verificar requisitos
./check_requirements.sh

# 2. Configurar inventario
cp inventories/clients_example.yml inventories/clients.yml
nano inventories/clients.yml

# 3. Ejecutar playbook
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml
```

**Documentación completa:** [`docs/QUICKSTART_CLIENTS.md`](docs/QUICKSTART_CLIENTS.md) | [`docs/CONFIGURE_CLIENTS.md`](docs/CONFIGURE_CLIENTS.md)

---

## 🔐 Seguridad

### Credenciales sensibles

**⚠️ IMPORTANTE:** Usa **Ansible Vault** para contraseñas:

```bash
# Crear archivo de vault
ansible-vault create group_vars/all/vault.yml

# Editar vault
ansible-vault edit group_vars/all/vault.yml

# Ejecutar playbook con vault
ansible-playbook -i inventories/production.yml playbooks/site.yml --ask-vault-pass
```

### Variables a encriptar

- Contraseñas de Active Directory
- Contraseñas de usuarios
- Credenciales de API (alternativo al archivo)
- Claves de correo/relay

---

## 📚 Documentación

| Archivo | Descripción |
|---------|-------------|
| [`docs/README.md`](docs/README.md) | 📚 Índice de documentación |
| [`docs/README_CONFIGURACION.md`](docs/README_CONFIGURACION.md) | 🌟 Guía de inicio rápido |
| [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md) | 📖 Guía completa con troubleshooting |
| [`docs/QUICKSTART_CLIENTS.md`](docs/QUICKSTART_CLIENTS.md) | ⚡ Guía rápida de clientes (5 min) |
| [`docs/CONFIGURE_CLIENTS.md`](docs/CONFIGURE_CLIENTS.md) | 📖 Documentación completa de clientes |
| [`docs/COMMANDS.md`](docs/COMMANDS.md) | 📋 Referencia de comandos útiles |
| [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md) | 📊 Diagramas detallados |

---

## 🛠️ Troubleshooting

Consulta [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md) para solución de problemas detallada.

---

## 🔄 Actualizaciones

### Actualizar la colección oxlorg.opnsense

```bash
ansible-galaxy collection install oxlorg.opnsense --force
```

### Actualizar la configuración

```bash
# Editar variables
nano group_vars/opnsense/dns.yml

# Aplicar cambios
ansible-playbook -i inventories/production.yml playbooks/opnsense/opnsense.yml --tags dns
```

---

## 📝 Licencia

Este proyecto está bajo la licencia MIT. La colección `oxlorg.opnsense` tiene su propia licencia.

---

## 🙏 Agradecimientos

- [oxlorg/opnsense](https://github.com/O-X-L/ansible-opnsense) - Colección de Ansible para OPNsense
- [Zentyal](https://zentyal.com/) - Servidor de directorio y DNS
- [Ansible](https://www.ansible.com/) - Herramienta de automatización

---

**¡Disfruta de tu infraestructura automatizada! 🎉**
