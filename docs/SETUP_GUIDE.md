# Configuración de OPNsense con Ansible

Este proyecto automatiza la configuración de tu router OPNsense con las especificaciones exactas que necesitas.

## 📋 Requisitos Previos

### 1. Dependencias en tu máquina local

```bash
# Instalar httpx (requerido por la colección)
python3 -m pip install --upgrade httpx

# Instalar Ansible
python3 -m pip install ansible

# Instalar la colección oxlorg.opnsense
ansible-galaxy collection install oxlorg.opnsense
```

### 2. Configurar credenciales de API en OPNsense

1. Accede a tu OPNsense: `https://192.168.1.1`
2. Ve a **System > Access > Users**
3. Edita el usuario `root` o crea un usuario nuevo
4. Baja hasta la sección **API keys**
5. Haz clic en **+** para generar una nueva clave API
6. **Guarda la clave y el secreto** (solo se muestran una vez)

### 3. Guardar las credenciales de forma segura

Crea el archivo de credenciales:

```bash
mkdir -p ~/.opnsense
nano ~/.opnsense/api_credentials.txt
```

Añade tus credenciales (formato: `key secret`):

```
tu_api_key_aqui tu_api_secret_aqui
```

Protege el archivo:

```bash
chmod 600 ~/.opnsense/api_credentials.txt
```

## 🏗️ Estructura del Proyecto

```
ansible-opnsense/
├── inventory.yml              # Inventario de hosts
├── opnsense.yml              # Playbook principal
├── group_vars/
│   ├── all.yml               # Variables globales e interfaces
│   ├── dhcp.yml              # Configuración DHCPv6 (Kea)
│   └── dns.yml               # Configuración DNS (Unbound)
├── host_vars/                # (Opcional) Variables por host
└── tests/
    └── 1_dependencies.yml    # Playbook simplificado de dependencias
```

## ⚙️ Configuración

### 1. Editar el inventario

Edita `inventory.yml` y ajusta la IP de tu OPNsense:

```yaml
opnsense:
  ansible_host: 192.168.1.1  # ⚠️ Cambiar por tu IP real
```

### 2. Revisar las variables

#### `group_vars/all.yml` - Interfaces y configuración básica

- Verifica que los nombres de dispositivos (`vmx0`, `vmx1`, `vmx2`) coincidan con tu OPNsense
- Puedes ver los nombres reales en: **Interfaces > Assignments**

#### `group_vars/dhcp.yml` - DHCPv6

- **Subred**: `fd00:10::/64`
- **Rango**: `fd00:10::1000` a `fd00:10::2000`
- **DNS**: `fd00:10::1` (el propio OPNsense)
- **Dominio**: `gamecenter.lan`

#### `group_vars/dns.yml` - Unbound DNS

- **DNS64**: Habilitado (para el bug del cliente Ubuntu)
- **Dominio privado**: `gamecenter.lan`
- **Forwarding**: Consultas de `gamecenter.lan` → Zentyal (`192.168.1.10`)

## 🚀 Uso

### Ejecutar el playbook completo

```bash
ansible-playbook -i inventory.yml opnsense.yml
```

### Ejecutar solo ciertas fases (usando tags)

```bash
# Solo instalar paquetes
ansible-playbook -i inventory.yml opnsense.yml --tags packages

# Solo configurar DHCPv6
ansible-playbook -i inventory.yml opnsense.yml --tags dhcp

# Solo configurar DNS
ansible-playbook -i inventory.yml opnsense.yml --tags dns

# Solo recargar servicios
ansible-playbook -i inventory.yml opnsense.yml --tags reload
```

### Modo dry-run (check mode)

Para ver qué cambiaría sin aplicar nada:

```bash
ansible-playbook -i inventory.yml opnsense.yml --check
```

### Modo verbose (para debugging)

```bash
ansible-playbook -i inventory.yml opnsense.yml -v   # verbose
ansible-playbook -i inventory.yml opnsense.yml -vv  # más verbose
ansible-playbook -i inventory.yml opnsense.yml -vvv # máximo verbose
```

## ⚠️ Configuraciones Manuales Pendientes

### Router Advertisements (RA)

**Actualmente no hay un módulo Ansible para Router Advertisements**. Debes configurarlo manualmente:

1. Ve a **Services > Router Advertisements**
2. Selecciona la interfaz **LAN**
3. Configura:
   - **Router Advertisements**: `Assisted`
   - **Router Priority**: `normal` (default)
4. Haz clic en **Save**

### Interfaces Físicas

Si necesitas configurar las interfaces desde cero (LAN, WAN), hazlo manualmente:

1. **Interfaces > Assignments**: Asignar interfaces físicas
2. **Interfaces > LAN**: Configurar IP estática (`192.168.1.1/24`) e IPv6 (`fd00:10::1/64`)
3. **Interfaces > WAN_INTERNET**: Configurar como DHCP Client (IPv4) y DHCPv6 Client (IPv6)
4. **Interfaces > WAN_LAB**: Configurar según necesites

## 🔍 Verificación

Después de ejecutar el playbook, verifica que todo funcione:

### 1. Servicios activos

```bash
# En el OPNsense, vía SSH o GUI:
# Services > Unbound DNS > General → Estado: Running
# Services > Kea DHCP > General → Estado: Running
```

### 2. DHCPv6 funciona

```bash
# En un cliente Linux Ubuntu con IPv6:
ip -6 addr show

# Deberías ver una IPv6 en el rango fd00:10::1000 - fd00:10::2000
```

### 3. DNS funciona

```bash
# En un cliente:
nslookup zentyal.gamecenter.lan

# Debería resolver a 192.168.1.10
```

### 4. DNS64 funciona

```bash
# En un cliente con solo IPv6:
ping -6 google.com

# Debería funcionar gracias a DNS64
```

## 🐛 Troubleshooting

### Error: "Could not connect to firewall API"

- Verifica que la IP en `inventory.yml` sea correcta
- Verifica que las credenciales en `~/.opnsense/api_credentials.txt` sean correctas
- Verifica que puedas hacer ping al OPNsense

### Error: "Module dhcp_subnet failed"

- Asegúrate de que el plugin `os-kea` esté instalado:
  ```bash
  ansible-playbook -i inventory.yml opnsense.yml --tags packages
  ```

### DHCPv6 no asigna IPs

- Verifica que Router Advertisements esté en modo **Assisted**
- Verifica que la subred DHCPv6 (`fd00:10::/64`) coincida con la IPv6 de la interfaz LAN

### DNS Forwarding no funciona

- Verifica que el servidor Zentyal (`192.168.1.10`) esté accesible
- Verifica que Zentyal tenga el servicio DNS activo

## 📚 Documentación Adicional

- [Documentación de oxlorg.opnsense](https://ansible-opnsense.oxl.app/)
- [GitHub del proyecto](https://github.com/O-X-L/ansible-opnsense)
- [Documentación oficial de OPNsense](https://docs.opnsense.org/)

## 📝 Notas Importantes

1. **Backup antes de ejecutar**: Haz un backup de tu configuración actual:
   - GUI: **System > Configuration > Backups > Download configuration**

2. **Prueba en modo check**: Siempre puedes usar `--check` para ver qué cambiaría

3. **Tags**: Usa tags para ejecutar solo partes específicas del playbook

4. **Idempotencia**: El playbook es idempotente, puedes ejecutarlo múltiples veces sin problemas

---

**¡Listo!** Tu OPNsense debería estar configurado automáticamente con Ansible. 🎉
