# Referencia Rápida de Comandos

## 🚀 Comandos Básicos

### Setup inicial
```bash
./setup.sh
```

### Probar conexión
```bash
ansible-playbook -i inventory.yml test_connection.yml
```

### Ver qué cambiaría (dry-run)
```bash
ansible-playbook -i inventory.yml opnsense.yml --check
```

### Ejecutar configuración completa
```bash
ansible-playbook -i inventory.yml opnsense.yml
```

## 🏷️ Comandos con Tags

### Solo instalar paquetes
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags packages
```

### Solo configurar DHCPv6
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags dhcp
```

### Solo configurar DNS (Unbound)
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags dns
```

### Solo configurar DNS Forwarding
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags forwarding
```

### Solo recargar servicios
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags reload
```

### Múltiples tags
```bash
ansible-playbook -i inventory.yml opnsense.yml --tags "dns,dhcp"
```

## 🐛 Debugging

### Verbose (nivel 1)
```bash
ansible-playbook -i inventory.yml opnsense.yml -v
```

### Muy verbose (nivel 2)
```bash
ansible-playbook -i inventory.yml opnsense.yml -vv
```

### Máximo verbose (nivel 3)
```bash
ansible-playbook -i inventory.yml opnsense.yml -vvv
```

### Ver cambios en formato diff
```bash
ansible-playbook -i inventory.yml opnsense.yml --diff
```

### Combinar check + diff + verbose
```bash
ansible-playbook -i inventory.yml opnsense.yml --check --diff -v
```

## 📊 Comandos de Información

### Listar hosts en el inventario
```bash
ansible-inventory -i inventory.yml --list
```

### Ver variables de un host
```bash
ansible-inventory -i inventory.yml --host opnsense --yaml
```

### Ver todas las variables (incluye group_vars)
```bash
ansible opnsense -i inventory.yml -m debug -a "var=hostvars[inventory_hostname]"
```

### Validar sintaxis del playbook
```bash
ansible-playbook -i inventory.yml opnsense.yml --syntax-check
```

### Listar todas las tareas
```bash
ansible-playbook -i inventory.yml opnsense.yml --list-tasks
```

### Listar todos los tags
```bash
ansible-playbook -i inventory.yml opnsense.yml --list-tags
```

## 🔧 Comandos para Módulos Específicos

### Ver documentación de un módulo
```bash
ansible-doc oxlorg.opnsense.unbound_general
ansible-doc oxlorg.opnsense.dhcp_subnet
ansible-doc oxlorg.opnsense.unbound_forward
```

### Listar todos los módulos de la colección
```bash
ansible-doc -l oxlorg.opnsense
```

## 📝 Comandos de Git (para versionar tus cambios)

### Inicializar repositorio (si no está ya)
```bash
git init
git add .
git commit -m "Configuración inicial de OPNsense"
```

### Ver cambios
```bash
git status
git diff
```

### Guardar cambios
```bash
git add group_vars/
git commit -m "Actualizar configuración de DNS"
```

### Crear backup de rama actual
```bash
git branch backup-$(date +%Y%m%d)
```

## 🔐 Comandos para Credenciales

### Ver credenciales (con cuidado!)
```bash
cat ~/.opnsense/api_credentials.txt
```

### Cambiar permisos de credenciales
```bash
chmod 600 ~/.opnsense/api_credentials.txt
```

### Probar credenciales con curl
```bash
# Extraer key y secret
KEY=$(awk '{print $1}' ~/.opnsense/api_credentials.txt)
SECRET=$(awk '{print $2}' ~/.opnsense/api_credentials.txt)

# Probar conexión
curl -k -u "$KEY:$SECRET" https://192.168.1.1/api/core/system/status
```

## 🔄 Comandos de OPNsense (vía API)

### Reiniciar servicios manualmente
```bash
ansible opnsense -i inventory.yml -m oxlorg.opnsense.service -a "name=unbound action=restart"
ansible opnsense -i inventory.yml -m oxlorg.opnsense.service -a "name=kea-dhcp6 action=restart"
```

### Listar configuración actual
```bash
ansible opnsense -i inventory.yml -m oxlorg.opnsense.list -a "target=unbound_general"
ansible opnsense -i inventory.yml -m oxlorg.opnsense.list -a "target=dhcp_subnet"
```

## 📦 Actualizar Colección

### Actualizar a la última versión
```bash
ansible-galaxy collection install oxlorg.opnsense --force
```

### Instalar versión específica
```bash
ansible-galaxy collection install oxlorg.opnsense:25.3.7
```

### Ver versión instalada
```bash
ansible-galaxy collection list oxlorg.opnsense
```

## 🎯 Comandos para Tareas Específicas

### Solo ejecutar una tarea específica (por nombre)
```bash
ansible-playbook -i inventory.yml opnsense.yml --start-at-task="Configurar Unbound DNS general"
```

### Limitar ejecución a un host específico
```bash
ansible-playbook -i inventory.yml opnsense.yml --limit opnsense
```

### Ejecutar con variables extra
```bash
ansible-playbook -i inventory.yml opnsense.yml -e "opnsense_unbound_general.dns64=false"
```

## 🧹 Limpieza

### Eliminar archivos temporales de Ansible
```bash
rm -rf ~/.ansible/tmp/*
```

### Ver logs de Ansible (si están habilitados)
```bash
cat ~/.ansible.log
```

---

**Tip**: Añade estos comandos a tu historial de bash con alias:

```bash
# Añade a ~/.bashrc
alias ans-check='ansible-playbook -i inventory.yml opnsense.yml --check'
alias ans-run='ansible-playbook -i inventory.yml opnsense.yml'
alias ans-test='ansible-playbook -i inventory.yml test_connection.yml'
```
