#!/bin/bash
# Quick Reference - Comandos Comunes del Proyecto

cat << 'EOF'
╔══════════════════════════════════════════════════════════════╗
║     🚀 REFERENCIA RÁPIDA - Comandos del Proyecto            ║
╚══════════════════════════════════════════════════════════════╝

📦 TERRAFORM - Gestión de VMs
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🆕 Crear VMs (Modo Interactivo - RECOMENDADO)
  └─➤ ./create_vm.sh

  🔧 Terraform Manual
  ├─➤ cd terraform/
  ├─➤ terraform init                    # Primera vez
  ├─➤ terraform plan -var-file=terraform.tfvars -var-file=vms.tfvars
  ├─➤ terraform apply -var-file=terraform.tfvars -var-file=vms.tfvars
  └─➤ terraform destroy -var-file=terraform.tfvars -var-file=vms.tfvars

  📊 Ver Estado
  ├─➤ terraform show
  ├─➤ terraform output
  └─➤ terraform output ansible_inventory_snippet

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎭 ANSIBLE - Configuración de VMs
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🌐 Configurar Todo
  └─➤ ansible-playbook -i inventories/production.yml playbooks/site.yml

  🖥️ Solo Zentyal
  └─➤ ansible-playbook -i inventories/production.yml playbooks/zentyal/zentyal_setup.yml

  🐧 Solo Ubuntu Clients
  └─➤ ansible-playbook -i inventories/production.yml playbooks/clients/ubuntu_setup.yml

  🪟 Solo Windows Clients
  └─➤ ansible-playbook -i inventories/production.yml playbooks/clients/windows_setup.yml

  🔍 Modo Check (preview de cambios)
  └─➤ ansible-playbook -i inventories/production.yml playbooks/site.yml --check

  🏷️ Por Tags
  ├─➤ ansible-playbook ... --tags zentyal
  ├─➤ ansible-playbook ... --tags clients
  └─➤ ansible-playbook ... --tags ubuntu,windows

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔧 ESXi - Comandos SSH
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🔌 Conectar a ESXi
  └─➤ ssh root@192.168.1.5

  📂 Ver ISOs
  └─➤ ls -lh /vmfs/volumes/datastore1/ISO/

  💾 Ver Espacio en Datastore
  └─➤ df -h /vmfs/volumes/datastore1/

  🖥️ Listar VMs
  └─➤ vim-cmd vmsvc/getallvms

  🔄 Reiniciar VM
  └─➤ vim-cmd vmsvc/power.reboot <VM_ID>

  📸 Ver Snapshots
  └─➤ vim-cmd vmsvc/snapshot.get <VM_ID>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔥 OPNsense - Comandos de Consola
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🌐 Acceso Web
  └─➤ https://192.168.1.1
      Usuario: root
      Password: opnsense (cambiar después)

  🔌 SSH a OPNsense
  └─➤ ssh root@192.168.1.1

  🔍 Ver Estado de Servicios
  ├─➤ service unbound status        # DNS
  ├─➤ service kea-dhcp4 status      # DHCP IPv4
  └─➤ service kea-dhcp6 status      # DHCP IPv6

  🔄 Reiniciar Servicios
  ├─➤ service unbound restart
  ├─➤ service kea-dhcp4 restart
  └─➤ service kea-dhcp6 restart

  💾 Backup de Configuración
  └─➤ GUI: System > Configuration > Backups > Download

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🐛 TROUBLESHOOTING
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🔍 Verificar Conectividad
  ├─➤ ping 192.168.1.1              # OPNsense
  ├─➤ ping 192.168.1.10             # Zentyal
  └─➤ ping 192.168.1.5              # ESXi

  📡 Test DNS
  ├─➤ nslookup gamecenter.lan 192.168.1.1
  └─➤ dig @192.168.1.1 gamecenter.lan

  🔌 Test SSH a ESXi
  └─➤ ssh -v root@192.168.1.5

  📊 Ver Logs de Terraform
  └─➤ cd terraform/ && terraform apply -debug

  📋 Ver Logs de Ansible
  └─➤ ansible-playbook ... -vvv

  🌐 Verificar IP de tu máquina
  ├─➤ ip addr show                  # Linux
  └─➤ ipconfig                       # Windows

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 DOCUMENTACIÓN
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ⭐ Leer primero
  └─➤ cat REQUISITOS_ESXI.md

  📖 Documentos importantes
  ├─➤ cat RESUMEN_PROYECTO.md       # Este resumen
  ├─➤ cat README.md                 # Introducción
  ├─➤ cat terraform/README.md       # Guía de Terraform
  └─➤ ls docs/                      # Más documentación

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔒 SEGURIDAD
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  🔐 Proteger Archivos Sensibles
  ├─➤ chmod 600 terraform/terraform.tfvars
  ├─➤ chmod 600 terraform/vms.tfvars
  └─➤ chmod 600 ~/.opnsense/api_credentials.txt

  🔑 Usar Ansible Vault
  ├─➤ ansible-vault create group_vars/all/vault.yml
  ├─➤ ansible-vault edit group_vars/all/vault.yml
  └─➤ ansible-playbook ... --ask-vault-pass

  💾 Backup de OPNsense
  ├─➤ GUI: System > Configuration > Backups
  └─➤ ESXi: VM > Snapshots > Take snapshot

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 WORKFLOW TÍPICO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  1. Crear VM con Terraform
     └─➤ ./create_vm.sh
         • Crear nueva VM
         • Aplicar configuración

  2. Instalar SO manualmente
     └─➤ Conectar a VM desde vSphere Client
         • La ISO ya está montada
         • Seguir instalador del SO

  3. Configurar con Ansible
     ├─➤ Agregar al inventario: nano inventories/production.yml
     └─➤ ansible-playbook -i inventories/production.yml playbooks/...

  4. Verificar
     ├─➤ ping <IP_VM>
     └─➤ ssh usuario@<IP_VM>

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💡 TIPS ÚTILES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  • Siempre lee REQUISITOS_ESXI.md primero
  • Mantén backups de OPNsense actualizados
  • Usa el script create_vm.sh para crear VMs
  • Protege terraform.tfvars con chmod 600
  • OPNsense NO se gestiona con Terraform/Ansible
  • Las ISOs deben estar en ESXi antes de crear VMs
  • Terraform crea VMs vacías, tú instalas el SO

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

¿Necesitas ayuda? Ejecuta: cat RESUMEN_PROYECTO.md

EOF
