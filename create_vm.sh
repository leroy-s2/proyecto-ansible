#!/bin/bash
#
# Script interactivo para crear VMs en ESXi usando Terraform
# Proyecto: ansible-OPNsense-Zentyal-Clients
#

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Variables globales
TERRAFORM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/terraform" && pwd)"
VMS_FILE="$TERRAFORM_DIR/vms.tfvars"
TFVARS_FILE="$TERRAFORM_DIR/terraform.tfvars"

# Banner
show_banner() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║         🖥️  CREADOR DE VMs PARA ESXi - TERRAFORM 🖥️          ║"
    echo "║                  gamecenter.lan Infrastructure                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
}

# Funciones de utilidad
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}${BOLD}▶ $1${NC}"
}

# Verificar requisitos
check_requirements() {
    print_step "Verificando requisitos..."
    
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform no está instalado"
        echo "Instala Terraform desde: https://www.terraform.io/downloads"
        exit 1
    fi
    
    print_info "Terraform encontrado: $(terraform version -json | grep -o '"terraform_version":"[^"]*' | cut -d'"' -f4)"
    
    if [ ! -f "$TFVARS_FILE" ]; then
        print_warning "No existe terraform.tfvars"
        echo ""
        echo "¿Quieres crear uno ahora? (s/n): "
        read -r response
        if [[ "$response" =~ ^([sS]|[yY])$ ]]; then
            configure_esxi
        else
            print_error "Necesitas configurar terraform.tfvars primero"
            exit 1
        fi
    fi
    
    echo ""
}

# Configurar conexión a ESXi
configure_esxi() {
    print_step "Configuración de ESXi"
    echo ""
    
    read -p "Hostname/IP de ESXi: " esxi_host
    read -p "Puerto SSH (default: 22): " esxi_port
    esxi_port=${esxi_port:-22}
    read -p "Usuario (default: root): " esxi_user
    esxi_user=${esxi_user:-root}
    read -sp "Contraseña: " esxi_pass
    echo ""
    read -p "Nombre del datastore (default: datastore1): " datastore
    datastore=${datastore:-datastore1}
    read -p "Ruta de ISOs en datastore: " iso_path
    
    # Crear archivo terraform.tfvars
    cat > "$TFVARS_FILE" <<EOF
# Configuración generada por create_vm.sh
esxi_hostname = "$esxi_host"
esxi_hostport = $esxi_port
esxi_username = "$esxi_user"
esxi_password = "$esxi_pass"
datastore     = "$datastore"
iso_datastore_path = "$iso_path"
EOF
    
    print_info "Configuración guardada en $TFVARS_FILE"
    echo ""
}

# Menú principal
main_menu() {
    while true; do
        show_banner
        echo -e "${BOLD}¿Qué deseas hacer?${NC}"
        echo ""
        echo "  1) 🆕 Crear una nueva VM"
        echo "  2) 📋 Ver VMs configuradas"
        echo "  3) 🚀 Aplicar configuración (crear VMs en ESXi)"
        echo "  4) 🗑️  Eliminar una VM"
        echo "  5) 💾 Exportar inventario para Ansible"
        echo "  6) ⚙️  Configurar conexión a ESXi"
        echo "  7) 🚪 Salir"
        echo ""
        read -p "Selecciona una opción [1-7]: " choice
        
        case $choice in
            1) create_vm_wizard ;;
            2) list_vms ;;
            3) apply_terraform ;;
            4) delete_vm ;;
            5) export_ansible_inventory ;;
            6) configure_esxi ;;
            7) echo "¡Hasta luego!"; exit 0 ;;
            *) print_error "Opción inválida" ;;
        esac
        
        echo ""
        read -p "Presiona Enter para continuar..."
    done
}

# Asistente para crear VM
create_vm_wizard() {
    show_banner
    print_step "Asistente de Creación de VM"
    echo ""
    
    # Nombre de la VM
    read -p "Nombre de la VM: " vm_name
    if [ -z "$vm_name" ]; then
        print_error "El nombre no puede estar vacío"
        return
    fi
    
    # Tipo de VM
    echo ""
    echo "Tipo de VM:"
    echo "  1) Zentyal Server"
    echo "  2) Ubuntu Desktop/Server"
    echo "  3) Windows 10/11"
    read -p "Selecciona tipo [1-3]: " vm_type_choice
    
    case $vm_type_choice in
        1) vm_type="zentyal" ;;
        2) vm_type="ubuntu" ;;
        3) vm_type="windows" ;;
        *) print_error "Tipo inválido"; return ;;
    esac
    
    # IP Address
    echo ""
    read -p "Dirección IP (dejar vacío para DHCP): " ip_address
    
    # Recursos
    echo ""
    print_info "Recursos (dejar vacío para usar valores por defecto)"
    read -p "CPUs [default según tipo]: " cpus
    read -p "Memoria RAM en MB [default según tipo]: " memory
    read -p "Disco en GB [default según tipo]: " disk
    
    # Confirmar
    echo ""
    echo -e "${CYAN}${BOLD}Resumen:${NC}"
    echo "  Nombre: $vm_name"
    echo "  Tipo: $vm_type"
    echo "  IP: ${ip_address:-DHCP}"
    [ -n "$cpus" ] && echo "  CPUs: $cpus"
    [ -n "$memory" ] && echo "  RAM: $memory MB"
    [ -n "$disk" ] && echo "  Disco: $disk GB"
    echo ""
    read -p "¿Confirmar creación? (s/n): " confirm
    
    if [[ ! "$confirm" =~ ^([sS]|[yY])$ ]]; then
        print_warning "Operación cancelada"
        return
    fi
    
    # Agregar VM al archivo
    add_vm_to_config "$vm_name" "$vm_type" "$ip_address" "$cpus" "$memory" "$disk"
    print_info "VM '$vm_name' agregada a la configuración"
}

# Agregar VM a vms.tfvars
add_vm_to_config() {
    local name=$1
    local type=$2
    local ip=$3
    local cpus=$4
    local memory=$5
    local disk=$6
    
    # Crear archivo si no existe
    if [ ! -f "$VMS_FILE" ]; then
        echo "vms = {" > "$VMS_FILE"
        echo "}" >> "$VMS_FILE"
    fi
    
    # Construir entrada
    local entry="  \"$name\" = {\n"
    entry+="    type = \"$type\"\n"
    [ -n "$ip" ] && entry+="    ip_address = \"$ip\"\n"
    [ -n "$cpus" ] && entry+="    num_cpus = $cpus\n"
    [ -n "$memory" ] && entry+="    memory_mb = $memory\n"
    [ -n "$disk" ] && entry+="    disk_size_gb = $disk\n"
    entry+="  }"
    
    # Insertar antes del último }
    sed -i "s/^}$/  $entry\n}/" "$VMS_FILE"
    
    # Limpiar y formatear
    sed -i 's/\\n/\n/g' "$VMS_FILE"
}

# Listar VMs configuradas
list_vms() {
    show_banner
    print_step "VMs Configuradas"
    echo ""
    
    if [ ! -f "$VMS_FILE" ]; then
        print_warning "No hay VMs configuradas aún"
        return
    fi
    
    echo -e "${CYAN}Contenido de vms.tfvars:${NC}"
    cat "$VMS_FILE"
    echo ""
}

# Aplicar con Terraform
apply_terraform() {
    show_banner
    print_step "Aplicando Configuración con Terraform"
    echo ""
    
    cd "$TERRAFORM_DIR"
    
    print_info "Inicializando Terraform..."
    terraform init
    
    echo ""
    print_info "Planeando cambios..."
    terraform plan -var-file=terraform.tfvars -var-file=vms.tfvars
    
    echo ""
    read -p "¿Aplicar estos cambios? (s/n): " confirm
    if [[ "$confirm" =~ ^([sS]|[yY])$ ]]; then
        terraform apply -var-file=terraform.tfvars -var-file=vms.tfvars -auto-approve
        print_info "¡VMs creadas exitosamente!"
    else
        print_warning "Operación cancelada"
    fi
}

# Eliminar VM
delete_vm() {
    show_banner
    print_step "Eliminar VM"
    echo ""
    
    read -p "Nombre de la VM a eliminar: " vm_name
    
    if [ -f "$VMS_FILE" ]; then
        # Backup
        cp "$VMS_FILE" "${VMS_FILE}.backup"
        
        # Eliminar entrada
        sed -i "/\"$vm_name\"/,/^  }/d" "$VMS_FILE"
        
        print_info "VM '$vm_name' eliminada de la configuración"
        print_warning "Ejecuta 'Aplicar configuración' para eliminarla de ESXi"
    else
        print_error "No hay configuración de VMs"
    fi
}

# Exportar inventario para Ansible
export_ansible_inventory() {
    show_banner
    print_step "Exportar Inventario para Ansible"
    echo ""
    
    cd "$TERRAFORM_DIR"
    
    if [ ! -f "terraform.tfstate" ]; then
        print_warning "No hay infraestructura creada aún"
        return
    fi
    
    local inventory_file="../inventories/terraform_vms.yml"
    
    print_info "Generando inventario..."
    terraform output -json | jq -r '.ansible_inventory_snippet.value' > "$inventory_file"
    
    print_info "Inventario exportado a: $inventory_file"
    echo ""
    cat "$inventory_file"
}

# Iniciar
check_requirements
main_menu
