#!/bin/bash
#
# Script de configuración inicial para Ansible + OPNsense
# Este script te ayuda a configurar todo lo necesario para usar el playbook
#

set -e

echo "=============================================="
echo "Configuración inicial de Ansible + OPNsense"
echo "=============================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Función para imprimir mensajes
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 1. Verificar Python
print_info "Verificando instalación de Python..."
if ! command -v python3 &> /dev/null; then
    print_error "Python3 no está instalado. Por favor, instálalo primero."
    exit 1
fi
print_info "Python3 encontrado: $(python3 --version)"

# 2. Instalar httpx
print_info "Instalando/actualizando httpx..."
python3 -m pip install --upgrade httpx --quiet
print_info "httpx instalado correctamente"

# 3. Verificar Ansible
print_info "Verificando instalación de Ansible..."
if ! command -v ansible &> /dev/null; then
    print_warning "Ansible no está instalado. ¿Quieres instalarlo ahora? (s/n)"
    read -r response
    if [[ "$response" =~ ^([sS]|[yY])$ ]]; then
        python3 -m pip install ansible
        print_info "Ansible instalado correctamente"
    else
        print_error "Ansible es necesario para continuar."
        exit 1
    fi
else
    print_info "Ansible encontrado: $(ansible --version | head -n1)"
fi

# 4. Instalar colección oxlorg.opnsense
print_info "Instalando/actualizando colección oxlorg.opnsense..."
ansible-galaxy collection install oxlorg.opnsense --force
print_info "Colección oxlorg.opnsense instalada correctamente"

# 5. Configurar credenciales de API
print_info "Configurando credenciales de API de OPNsense..."
mkdir -p ~/.opnsense

if [ -f ~/.opnsense/api_credentials.txt ]; then
    print_warning "Ya existe un archivo de credenciales en ~/.opnsense/api_credentials.txt"
    print_warning "¿Quieres sobrescribirlo? (s/n)"
    read -r response
    if [[ ! "$response" =~ ^([sS]|[yY])$ ]]; then
        print_info "Manteniendo credenciales existentes"
    else
        rm ~/.opnsense/api_credentials.txt
    fi
fi

if [ ! -f ~/.opnsense/api_credentials.txt ]; then
    echo ""
    echo "Para obtener las credenciales de API:"
    echo "1. Accede a tu OPNsense: https://192.168.1.1"
    echo "2. Ve a System > Access > Users"
    echo "3. Edita el usuario root (o crea uno nuevo)"
    echo "4. Baja hasta 'API keys' y haz clic en '+'"
    echo "5. Guarda la clave y el secreto"
    echo ""
    
    echo -n "Ingresa tu API Key: "
    read -r api_key
    echo -n "Ingresa tu API Secret: "
    read -r api_secret
    
    echo "$api_key $api_secret" > ~/.opnsense/api_credentials.txt
    chmod 600 ~/.opnsense/api_credentials.txt
    print_info "Credenciales guardadas en ~/.opnsense/api_credentials.txt"
fi

# 6. Verificar/actualizar IP del OPNsense en inventory.yml
print_info "Verificando configuración del inventario..."
if [ -f inventory.yml ]; then
    current_ip=$(grep "ansible_host:" inventory.yml | awk '{print $2}')
    print_info "IP actual en inventory.yml: $current_ip"
    
    echo -n "¿Es correcta esta IP? Si no, ingresa la IP correcta (o presiona Enter para mantenerla): "
    read -r new_ip
    
    if [ -n "$new_ip" ]; then
        sed -i.bak "s/ansible_host: .*/ansible_host: $new_ip/" inventory.yml
        print_info "IP actualizada a: $new_ip"
    fi
else
    print_error "No se encontró inventory.yml"
fi

# 7. Resumen
echo ""
echo "=============================================="
print_info "Configuración completada exitosamente!"
echo "=============================================="
echo ""
echo "Próximos pasos:"
echo ""
echo "1. Revisa las variables de configuración:"
echo "   - group_vars/all.yml   (interfaces)"
echo "   - group_vars/dhcp.yml  (DHCPv6)"
echo "   - group_vars/dns.yml   (Unbound DNS)"
echo ""
echo "2. Prueba la conexión (modo check):"
echo "   ansible-playbook -i inventory.yml opnsense.yml --check"
echo ""
echo "3. Ejecuta el playbook completo:"
echo "   ansible-playbook -i inventory.yml opnsense.yml"
echo ""
echo "Para más información, consulta SETUP_GUIDE.md"
echo ""
