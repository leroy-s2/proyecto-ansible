# 📊 Resumen Visual de la Configuración

## Arquitectura de Red

```
                                    ┌─────────────────────┐
                                    │    INTERNET         │
                                    │   (IPv4 + IPv6)     │
                                    └──────────┬──────────┘
                                               │
                                               │ DHCPv4/v6
                                      ┌────────▼────────┐
                                      │  vmx2 (WAN)     │
                                      │                 │
                        ┌─────────────┤   OPNsense      ├─────────────┐
                        │             │   Router        │             │
         ┌──────────────▼────┐        │                 │    ┌────────▼────────┐
         │ vmx0 (WAN_LAB)    │        └────────┬────────┘    │  vmx1 (LAN)     │
         │  DHCP Client      │                 │             │  192.168.1.1/24 │
         │                   │                 │             │  fd00:10::1/64  │
         └───────────────────┘                 │             └────────┬────────┘
                                               │                      │
                                    ┌──────────▼──────────┐          │
                                    │   Servicios:        │          │
                                    │   - Unbound DNS     │          │
                                    │   - Kea DHCPv6      │          │
                                    │   - Router Advert   │          │
                                    └─────────────────────┘          │
                                                                     │
                        ┌────────────────────────────────────────────┼────────────┐
                        │                                            │            │
               ┌────────▼────────┐                        ┌──────────▼────────┐  │
               │   Zentyal       │                        │   Clientes LAN    │  │
               │  192.168.1.10   │                        │  192.168.1.x/24   │  │
               │                 │◄───DNS Forwarding──────│  fd00:10::xxxx/64 │  │
               │  DNS Server     │    (gamecenter.lan)    │                   │  │
               └─────────────────┘                        └───────────────────┘  │
                                                                                 │
                                                                    ┌─────────────▼──────────┐
                                                                    │ DHCPv6 Pool:          │
                                                                    │ fd00:10::1000-::2000  │
                                                                    └───────────────────────┘
```

## Flujo de DNS

```
┌──────────────────────────────────────────────────────────────────┐
│                      Cliente solicita DNS                        │
│                      "server.gamecenter.lan"                     │
└────────────────────────────────┬─────────────────────────────────┘
                                 │
                                 ▼
                    ┌────────────────────────┐
                    │   OPNsense Unbound     │
                    │   (fd00:10::1)         │
                    │   - DNS64 Enabled      │
                    └────────┬───────────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
        ┌───────▼────────┐       ┌────────▼────────────┐
        │  *.gamecenter  │       │  Otros dominios     │
        │      .lan      │       │  (internet)         │
        └───────┬────────┘       └────────┬────────────┘
                │                         │
        ┌───────▼────────┐       ┌────────▼────────────┐
        │   Forward to   │       │  Resolver público   │
        │   Zentyal      │       │  (ISP/CloudFlare)   │
        │  192.168.1.10  │       └─────────────────────┘
        └────────────────┘
```

## Flujo de DHCPv6

```
┌───────────────────────────────────────────────────────────────────┐
│                   Cliente busca IPv6                              │
└────────────────────────────────┬──────────────────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │  Router Advertisement   │
                    │  Mode: Assisted         │
                    │  (SLAAC + DHCPv6)       │
                    └────────────┬────────────┘
                                 │
                ┌────────────────┴────────────────┐
                │                                 │
        ┌───────▼────────┐              ┌────────▼────────┐
        │  SLAAC para    │              │  DHCPv6 para    │
        │  dirección IP  │              │  DNS, Dominio   │
        └───────┬────────┘              └────────┬────────┘
                │                                 │
        ┌───────▼────────┐              ┌────────▼────────────┐
        │  Auto-config   │              │  Kea DHCPv6 Server  │
        │  fd00:10::xxx  │              │  Rango: ::1000-     │
        │  (basado en    │              │         ::2000      │
        │   MAC)         │              │  DNS: fd00:10::1    │
        └────────────────┘              └─────────────────────┘
```

## Configuración de Archivos

```
ansible-opnsense/
│
├── 📋 CONFIGURACIÓN BASE
│   ├── inventory.yml           → Define tu OPNsense (IP, credenciales)
│   ├── ansible.cfg             → Configuración de Ansible
│   └── .gitignore              → Ignorar archivos sensibles
│
├── 📦 PLAYBOOKS
│   ├── opnsense.yml            → Playbook PRINCIPAL (ejecuta todo)
│   ├── test_connection.yml     → Prueba de conectividad
│   └── tests/
│       └── 1_dependencies.yml  → Instala os-kea (simplificado)
│
├── 🗂️  VARIABLES
│   └── group_vars/
│       ├── all.yml             → Interfaces, configuración global
│       ├── dhcp.yml            → DHCPv6 (Kea) - Subredes y pools
│       └── dns.yml             → Unbound DNS - DNS64, Forwarding
│
├── 📚 DOCUMENTACIÓN
│   ├── SETUP_GUIDE.md          → Guía completa de instalación
│   ├── COMMANDS.md             → Referencia rápida de comandos
│   └── ARQUITECTURA.md         → Este archivo
│
└── 🔧 UTILIDADES
    └── setup.sh                → Script de configuración automática
```

## Variables Clave

### 🌐 Interfaces (`group_vars/all.yml`)

| Interfaz       | Dispositivo | IPv4          | IPv6           | Tipo      |
|----------------|-------------|---------------|----------------|-----------|
| **LAN**        | vmx1        | 192.168.1.1/24| fd00:10::1/64  | Estática  |
| **WAN_INTERNET** | vmx2      | DHCP Client   | DHCPv6 Client  | Dinámica  |
| **WAN_LAB**    | vmx0        | DHCP Client   | -              | Dinámica  |

### 📡 DHCPv6 (`group_vars/dhcp.yml`)

| Parámetro      | Valor                           |
|----------------|---------------------------------|
| **Subred**     | fd00:10::/64                   |
| **Rango**      | fd00:10::1000 - fd00:10::2000  |
| **Gateway**    | fd00:10::1                     |
| **DNS**        | fd00:10::1                     |
| **Dominio**    | gamecenter.lan                 |

### 🔍 DNS Unbound (`group_vars/dns.yml`)

| Parámetro              | Valor                    |
|------------------------|--------------------------|
| **Puerto**             | 53                       |
| **Interfaces**         | All                      |
| **DNS64**              | ✅ Habilitado            |
| **Prefijo DNS64**      | 64:ff9b::/96            |
| **Dominio Privado**    | gamecenter.lan          |
| **Forwarding**         | gamecenter.lan → 192.168.1.10 (Zentyal) |
| **DHCP Leases**        | ✅ Registrar en DNS      |

### 📻 Router Advertisements (Manual)

| Parámetro       | Valor       |
|-----------------|-------------|
| **Modo**        | Assisted    |
| **Interfaz**    | LAN         |
| **Priority**    | Normal      |

## Orden de Ejecución

```
1. setup.sh
   ├── Instala httpx
   ├── Instala Ansible
   ├── Instala colección oxlorg.opnsense
   └── Configura credenciales API

2. ansible-playbook opnsense.yml
   ├── FASE 1: Instalar os-kea
   ├── FASE 2: (Nota sobre interfaces)
   ├── FASE 3: (Nota sobre RA)
   ├── FASE 4: Configurar DHCPv6
   │   ├── dhcp_general (habilitar Kea)
   │   └── dhcp_subnet (crear subred)
   ├── FASE 5: Configurar DNS
   │   ├── unbound_general (DNS64, opciones)
   │   ├── unbound_forward (forwarding a Zentyal)
   │   └── unbound_host (hosts estáticos opcionales)
   └── FASE 6: Reiniciar servicios
       ├── Restart unbound
       └── Restart kea-dhcp6
```

## Verificación Post-Configuración

### ✅ Checklist

- [ ] **Dependencias instaladas**: `os-kea` presente en System > Firmware > Plugins
- [ ] **DHCPv6 activo**: Services > Kea DHCP > General (Estado: Running)
- [ ] **Unbound activo**: Services > Unbound DNS > General (Estado: Running)
- [ ] **Router Advertisements**: Services > Router Advertisements > LAN (Mode: Assisted) ⚠️ MANUAL
- [ ] **Cliente obtiene IPv6**: `ip -6 addr` muestra IPv6 en rango fd00:10::1000-2000
- [ ] **DNS funciona**: `nslookup server.gamecenter.lan` resuelve correctamente
- [ ] **DNS64 funciona**: `ping -6 google.com` funciona desde cliente solo-IPv6

### 🔧 Comandos de Verificación

```bash
# En el cliente Linux:
ip -6 addr show                           # Ver IPv6 asignada
nslookup server.gamecenter.lan            # Probar DNS
ping6 fd00:10::1                          # Ping al gateway
traceroute6 google.com                    # Ver ruta IPv6

# En OPNsense (SSH):
service unbound status                    # Estado de Unbound
service kea-dhcp6 status                  # Estado de Kea DHCPv6
radvd -d                                  # Debug de RA (si usas radvd)
```

## 🎯 Casos de Uso Comunes

### Cambiar rango DHCPv6

1. Edita `group_vars/dhcp.yml`
2. Modifica el valor de `pools`
3. Ejecuta: `ansible-playbook -i inventory.yml opnsense.yml --tags dhcp`

### Añadir forwarding DNS adicional

1. Edita `group_vars/dns.yml`
2. Añade entrada a `opnsense_unbound_forwards`
3. Ejecuta: `ansible-playbook -i inventory.yml opnsense.yml --tags forwarding`

### Deshabilitar DNS64

1. Edita `group_vars/dns.yml`
2. Cambia `dns64: false`
3. Ejecuta: `ansible-playbook -i inventory.yml opnsense.yml --tags dns`

### Añadir host estático

1. Edita `group_vars/dns.yml`
2. Descomenta y añade a `opnsense_unbound_hosts`
3. Ejecuta: `ansible-playbook -i inventory.yml opnsense.yml --tags hosts`

---

**Última actualización**: $(date)
