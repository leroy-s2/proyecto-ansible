# Configuración de Clientes - Documentación

## 📋 Descripción

Playbook `configure_clients.yml` que automatiza la configuración de clientes Windows y Ubuntu para:
- Unirse al dominio Active Directory `gamecenter.lan`
- Instalar y configurar Veyon para monitoreo remoto

## 🔧 Requisitos Previos

### Archivos Necesarios
Coloca estos archivos en el mismo directorio que el playbook:

1. **`gamecenter.key`** - Clave pública de Veyon
   ```bash
   # Generar clave en tu máquina control
   veyon-cli authkeys generate
   ```

2. **`Veyon-4.9.7-win64.msi`** - Instalador de Veyon para Windows
   ```bash
   # Descargar desde: https://veyon.io/download/
   wget https://github.com/veyon/veyon/releases/download/v4.9.7/veyon-4.9.7-win64.msi
   ```

### Configuración de Windows (WinRM)
Los clientes Windows deben tener WinRM habilitado:

```powershell
# Ejecutar en cada cliente Windows (como Administrador)
winrm quickconfig -q
Set-NetFirewallRule -Name "WINRM-HTTP-In-TCP" -RemoteAddress Any
```

### Variables de Inventario

```ini
[windows_clients]
win11-vm ansible_host=192.168.1.100

[linux_clients]
ubuntu-vm ansible_host=192.168.1.101

[windows_clients:vars]
ansible_user=Administrator
ansible_password=TuPasswordWindows
ansible_connection=winrm
ansible_winrm_transport=ntlm
ansible_winrm_server_cert_validation=ignore
ansible_port=5985

[linux_clients:vars]
ansible_user=tu-usuario
ansible_become_password=tu-password-sudo
```

## 🚀 Uso

### Ejecución Completa (Windows + Ubuntu)

```bash
# Ejecutar el playbook completo
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml

# Se te pedirá:
# - Contraseña del Administrator de Zentyal (2 veces para confirmar)
```

### Ejecución Solo Ubuntu

```bash
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --limit linux_clients
```

### Ejecución Solo Windows

```bash
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --limit windows_clients
```

### Modo Check (Simulación)

```bash
# Ver qué cambios se harían sin aplicarlos
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --check --diff
```

### Ejecución por Tags

```bash
# Solo instalar paquetes (sin unir al dominio)
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --tags packages

# Solo configurar Veyon
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --tags veyon

# Solo unión al dominio
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --tags domain

# Saltar el reinicio de Windows
ansible-playbook -i inventories/production.yml playbooks/configure_clients.yml \
  --skip-tags reboot
```

## 📊 Qué Hace el Playbook

### Para Clientes Ubuntu (`linux_clients`)

1. **Preparación**
   - Actualiza el cache de APT
   - Instala paquetes necesarios:
     - `realmd`, `sssd`, `sssd-ad`, `adcli`
     - `krb5-user`, `samba-common-bin`
     - `oddjob`, `oddjob-mkhomedir`

2. **Instalación de Veyon**
   - Añade el repositorio PPA de Veyon
   - Instala `veyon-service`

3. **Configuración de Red**
   - Configura DNS para apuntar a Zentyal (192.168.1.10)
   - Modifica `/etc/systemd/resolved.conf`

4. **Unión al Dominio**
   - Ejecuta `realm join gamecenter.lan`
   - Configura SSSD para permitir login sin FQDN
   - Configura creación automática de directorios home

5. **Despliegue de Veyon**
   - Copia `gamecenter.key` a `/etc/veyon/keys/public/`
   - Reinicia el servicio `veyon-service`

### Para Clientes Windows (`windows_clients`)

1. **Preparación**
   - Verifica conectividad WinRM con `win_ping`

2. **Configuración de Red**
   - Configura DNS primario: `192.168.1.10` (Zentyal)
   - Configura DNS secundario: `192.168.1.1` (OPNsense)
   - Configura sufijo de búsqueda: `gamecenter.lan`
   - Limpia cache DNS

3. **Validación**
   - Verifica resolución DNS con `nslookup`
   - Verifica conectividad con Zentyal

4. **Unión al Dominio**
   - Une la máquina al dominio usando `win_domain_membership`

5. **Instalación de Veyon**
   - Crea directorio `C:\ProgramData\Veyon\keys\public\`
   - Copia `gamecenter.key`
   - Copia el MSI de Veyon
   - Instala Veyon silenciosamente
   - Inicia el servicio `VeyonService`

6. **Firewall**
   - Abre puerto TCP 11100 para Veyon

7. **Reinicio**
   - Reinicia Windows para aplicar cambios del dominio

## 🔍 Verificación Post-Ejecución

### Ubuntu

```bash
# Verificar unión al dominio
sudo realm list

# Verificar usuarios del dominio
getent passwd administrator@gamecenter.lan

# Verificar servicio Veyon
systemctl status veyon-service

# Probar login con usuario del dominio
su - usuario_dominio@gamecenter.lan
```

### Windows

```powershell
# Verificar unión al dominio
(Get-WmiObject Win32_ComputerSystem).Domain

# Verificar servicio Veyon
Get-Service VeyonService

# Verificar firewall
Get-NetFirewallRule -Name "Veyon Service"
```

## 🐛 Troubleshooting

### Ubuntu: Error al unirse al dominio

```bash
# Verificar DNS
nslookup gamecenter.lan

# Verificar tiempo (debe estar sincronizado)
timedatectl status

# Verificar Kerberos
kinit administrator@GAMECENTER.LAN
klist

# Logs de realmd
journalctl -u realmd -f
```

### Windows: Error de DNS

```powershell
# Verificar DNS actual
Get-DnsClientServerAddress

# Forzar configuración manual
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "192.168.1.10","192.168.1.1"

# Verificar dominio
nslookup gamecenter.lan
```

### Windows: Error WinRM

```bash
# Desde la máquina Ansible, verificar conectividad
ansible windows_clients -m win_ping

# Si falla, verificar en el cliente Windows:
winrm enumerate winrm/config/Listener
Test-WSMan -ComputerName localhost
```

### Veyon no se conecta

```bash
# Ubuntu: Verificar permisos
ls -la /etc/veyon/keys/public/gamecenter.key
sudo systemctl restart veyon-service

# Windows: Verificar servicio
Get-Service VeyonService | Restart-Service
Test-NetConnection -ComputerName localhost -Port 11100
```

## 🔒 Seguridad

### Gestión de Contraseñas

**NO guardes la contraseña en el playbook.** Usa una de estas opciones:

#### Opción 1: vars_prompt (Actual)
```bash
# Te pedirá la contraseña al ejecutar
ansible-playbook playbooks/configure_clients.yml
```

#### Opción 2: Ansible Vault
```bash
# Crear archivo de vault
ansible-vault create group_vars/all/vault.yml

# Contenido:
vault_domain_admin_password: "TuPasswordSegura"

# En el playbook, cambiar:
domain_admin_password: "{{ vault_domain_admin_password }}"

# Ejecutar:
ansible-playbook playbooks/configure_clients.yml --ask-vault-pass
```

#### Opción 3: Variable de entorno
```bash
# Exportar password
export DOMAIN_ADMIN_PASSWORD='TuPasswordSegura'

# Modificar playbook para remover vars_prompt y usar:
domain_admin_password: "{{ lookup('env', 'DOMAIN_ADMIN_PASSWORD') }}"
```

## 📁 Estructura de Archivos

```
ansible-opnsense/
├── playbooks/
│   ├── configure_clients.yml      # Playbook principal
│   └── templates/
│       └── resolv.conf.j2         # Template DNS (opcional)
├── inventories/
│   └── production.yml             # Tu inventario
├── gamecenter.key                 # Clave pública Veyon (TU ARCHIVO)
└── Veyon-4.9.7-win64.msi         # Instalador Veyon (TU ARCHIVO)
```

## ⚠️ Notas Importantes

1. **Orden de Ejecución**: Ubuntu primero, Windows después (el playbook lo hace automáticamente)

2. **Reinicio de Windows**: El playbook reiniciará Windows automáticamente. Para evitarlo:
   ```bash
   --skip-tags reboot
   ```

3. **Clave de Veyon**: Usa la MISMA clave en tu servidor Veyon y en todos los clientes

4. **Nombres de Adaptador Windows**: Si tu adaptador no se llama "Ethernet", ajusta en el playbook o usa `*` (todos)

5. **Usuario de Dominio**: 
   - Ubuntu: `administrator@gamecenter.lan` o `administrator`
   - Windows: Debe ser FQDN `administrator@gamecenter.lan`

6. **Tiempo**: Asegúrate de que todos los sistemas tengan el tiempo sincronizado (NTP), crucial para Kerberos

## 📚 Referencias

- [Documentación Veyon](https://docs.veyon.io/)
- [Ansible Windows Modules](https://docs.ansible.com/ansible/latest/collections/ansible/windows/)
- [Red Hat: Joining a Linux System to Active Directory](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/integrating_rhel_systems_directly_with_windows_active_directory/connecting-rhel-systems-directly-to-ad-using-sssd_integrating-rhel-systems-directly-with-active-directory)

## 🎯 Próximos Pasos

Después de ejecutar este playbook:

1. **Prueba login con usuario del dominio** en ambos clientes
2. **Abre Veyon Master** en tu máquina de control
3. **Importa la clave privada** en Veyon Master
4. **Verifica que veas los clientes** en Veyon Master
5. **Configura GPOs en Zentyal** para gestionar los clientes

---

**¿Necesitas ayuda?** Consulta la sección de troubleshooting o abre un issue en el repositorio.
