# 🚀 Guía Rápida: Configuración de Clientes

## ⚡ Inicio Rápido (5 minutos)

### 1️⃣ Preparar Archivos
```bash
cd /home/leroy/Proyectos/ansible-opnsense

# Coloca estos archivos en el directorio raíz:
# - gamecenter.key (tu clave pública de Veyon)
# - Veyon-4.9.7-win64.msi (instalador de Veyon)
```

### 2️⃣ Configurar Inventario
```bash
# Copia el ejemplo
cp inventories/clients_example.yml inventories/clients.yml

# Edita con tus IPs y credenciales
nano inventories/clients.yml
```

### 3️⃣ Verificar Requisitos
```bash
# Ejecuta el script de verificación
./check_requirements.sh
```

### 4️⃣ Ejecutar Playbook
```bash
# Ejecutar configuración completa
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml

# Te pedirá la contraseña del Administrator de Zentyal
```

---

## 📋 Requisitos Previos

### En tu máquina Ansible (donde ejecutas el playbook):

```bash
# Instalar colecciones de Ansible
ansible-galaxy collection install ansible.windows
ansible-galaxy collection install community.windows

# Instalar dependencias Python
pip3 install pywinrm pexpect
```

### En los clientes Windows (ejecutar como Administrador):

```powershell
# Habilitar WinRM
winrm quickconfig -q
Set-Item WSMan:\localhost\Service\Auth\Basic -Value $true
Set-NetFirewallRule -Name "WINRM-HTTP-In-TCP" -RemoteAddress Any
```

### En los clientes Ubuntu:

```bash
# Asegurarse que SSH está habilitado
sudo systemctl enable ssh
sudo systemctl start ssh

# (Opcional) Copiar tu clave SSH
ssh-copy-id tu-usuario@192.168.1.101
```

---

## 🎯 Qué Hace el Playbook

| Plataforma | Acciones |
|------------|----------|
| **Ubuntu** | ✅ Instala paquetes de dominio<br>✅ Une al dominio AD<br>✅ Configura DNS<br>✅ Instala Veyon<br>✅ Configura home directories |
| **Windows** | ✅ Configura DNS<br>✅ Une al dominio AD<br>✅ Instala Veyon<br>✅ Configura firewall<br>✅ Reinicia el equipo |

---

## 🔧 Opciones de Ejecución

### Solo Ubuntu
```bash
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --limit linux_clients
```

### Solo Windows
```bash
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --limit windows_clients
```

### Solo Veyon (sin unir al dominio)
```bash
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --tags veyon
```

### Sin reiniciar Windows
```bash
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --skip-tags reboot
```

### Modo Check (simulación)
```bash
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --check --diff
```

---

## ✅ Verificación Post-Ejecución

### Ubuntu
```bash
# SSH al cliente
ssh usuario@192.168.1.101

# Verificar dominio
sudo realm list

# Verificar Veyon
systemctl status veyon-service
```

### Windows
```powershell
# Verificar dominio
(Get-WmiObject Win32_ComputerSystem).Domain
# Debe mostrar: gamecenter.lan

# Verificar Veyon
Get-Service VeyonService
# Debe mostrar: Running
```

---

## 🐛 Problemas Comunes

### Error: "unreachable" en Windows
- **Causa**: WinRM no está habilitado o credenciales incorrectas
- **Solución**: Ejecuta `winrm quickconfig` en el cliente Windows

### Error: "Authentication failed" en Ubuntu
- **Causa**: Credenciales SSH incorrectas o sudo sin permisos
- **Solución**: Verifica `ansible_user` y `ansible_become_password` en el inventario

### Error: "Failed to join domain"
- **Causa**: DNS no apunta a Zentyal o contraseña incorrecta
- **Solución**: 
  - Verifica DNS: `nslookup gamecenter.lan 192.168.1.10`
  - Verifica contraseña del Administrator

### Veyon no se conecta después
- **Causa**: Clave incorrecta o firewall bloqueando
- **Solución**:
  - Verifica que `gamecenter.key` es la clave pública correcta
  - Verifica puerto 11100: `telnet 192.168.1.101 11100`

---

## 📚 Documentación Completa

Para más detalles, troubleshooting avanzado y opciones de configuración:

📖 **[docs/CONFIGURE_CLIENTS.md](docs/CONFIGURE_CLIENTS.md)**

---

## 🔐 Seguridad

**⚠️ IMPORTANTE**: No dejes contraseñas en texto plano en tu inventario.

### Usar Ansible Vault (Recomendado)

```bash
# Crear vault
ansible-vault create group_vars/all/vault.yml

# Contenido:
vault_domain_admin_password: "TuPasswordSegura"
vault_windows_admin_password: "TuPasswordWindows"
vault_ubuntu_sudo_password: "TuPasswordUbuntu"

# En tu inventario, usa:
ansible_password: "{{ vault_windows_admin_password }}"
ansible_become_password: "{{ vault_ubuntu_sudo_password }}"

# Ejecutar con vault:
ansible-playbook -i inventories/clients.yml playbooks/configure_clients.yml \
  --ask-vault-pass
```

---

## 📞 Soporte

Si encuentras problemas:

1. Ejecuta `./check_requirements.sh` para verificar configuración
2. Ejecuta en modo check: `--check --diff`
3. Consulta la documentación completa: `docs/CONFIGURE_CLIENTS.md`
4. Revisa los logs de Ansible con `-vvv`

---

**¡Listo!** Tu infraestructura de clientes estará configurada y unida al dominio `gamecenter.lan` con Veyon instalado. 🎉
