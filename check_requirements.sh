#!/bin/bash
#
# Script de verificación de requisitos para configure_clients.yml
# Uso: ./check_requirements.sh
#

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Contadores
ERRORS=0
WARNINGS=0

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Verificación de Requisitos${NC}"
echo -e "${BLUE}========================================${NC}\n"

# ===========================================================================
# 1. Verificar archivos necesarios
# ===========================================================================
echo -e "${YELLOW}[1/6] Verificando archivos necesarios...${NC}"

if [ -f "gamecenter.key" ]; then
    echo -e "${GREEN}✓${NC} gamecenter.key encontrado"
else
    echo -e "${RED}✗${NC} gamecenter.key NO encontrado"
    echo -e "   ${YELLOW}Genera la clave con:${NC} veyon-cli authkeys generate"
    ((ERRORS++))
fi

if [ -f "Veyon-4.9.7-win64.msi" ]; then
    echo -e "${GREEN}✓${NC} Veyon-4.9.7-win64.msi encontrado"
else
    echo -e "${RED}✗${NC} Veyon-4.9.7-win64.msi NO encontrado"
    echo -e "   ${YELLOW}Descarga desde:${NC} https://github.com/veyon/veyon/releases/"
    ((ERRORS++))
fi

if [ -f "playbooks/configure_clients.yml" ]; then
    echo -e "${GREEN}✓${NC} Playbook configure_clients.yml encontrado"
else
    echo -e "${RED}✗${NC} Playbook configure_clients.yml NO encontrado"
    ((ERRORS++))
fi

# ===========================================================================
# 2. Verificar inventario
# ===========================================================================
echo -e "\n${YELLOW}[2/6] Verificando inventario...${NC}"

INVENTORY_FILES=(
    "inventories/production.yml"
    "inventories/clients.yml"
    "inventory.yml"
)

INVENTORY_FOUND=false
for inv in "${INVENTORY_FILES[@]}"; do
    if [ -f "$inv" ]; then
        echo -e "${GREEN}✓${NC} Inventario encontrado: $inv"
        INVENTORY_FOUND=true
        
        # Verificar que tenga grupos necesarios
        if grep -q "windows_clients" "$inv" && grep -q "linux_clients" "$inv"; then
            echo -e "${GREEN}✓${NC} Grupos windows_clients y linux_clients definidos"
        else
            echo -e "${YELLOW}⚠${NC} Falta definir windows_clients o linux_clients en $inv"
            ((WARNINGS++))
        fi
        break
    fi
done

if [ "$INVENTORY_FOUND" = false ]; then
    echo -e "${RED}✗${NC} No se encontró archivo de inventario"
    echo -e "   ${YELLOW}Copia el ejemplo:${NC} cp inventories/clients_example.yml inventories/clients.yml"
    ((ERRORS++))
fi

# ===========================================================================
# 3. Verificar colecciones Ansible
# ===========================================================================
echo -e "\n${YELLOW}[3/6] Verificando colecciones Ansible...${NC}"

if command -v ansible-galaxy &> /dev/null; then
    echo -e "${GREEN}✓${NC} ansible-galaxy disponible"
    
    # Verificar colección de Windows
    if ansible-galaxy collection list | grep -q "ansible.windows"; then
        echo -e "${GREEN}✓${NC} Colección ansible.windows instalada"
    else
        echo -e "${YELLOW}⚠${NC} Colección ansible.windows NO instalada"
        echo -e "   ${YELLOW}Instala con:${NC} ansible-galaxy collection install ansible.windows"
        ((WARNINGS++))
    fi
    
    # Verificar colección community.windows
    if ansible-galaxy collection list | grep -q "community.windows"; then
        echo -e "${GREEN}✓${NC} Colección community.windows instalada"
    else
        echo -e "${YELLOW}⚠${NC} Colección community.windows NO instalada"
        echo -e "   ${YELLOW}Instala con:${NC} ansible-galaxy collection install community.windows"
        ((WARNINGS++))
    fi
else
    echo -e "${RED}✗${NC} ansible-galaxy NO disponible"
    ((ERRORS++))
fi

# ===========================================================================
# 4. Verificar dependencias Python
# ===========================================================================
echo -e "\n${YELLOW}[4/6] Verificando dependencias Python...${NC}"

PYTHON_PACKAGES=(
    "pywinrm"
    "pexpect"
)

for pkg in "${PYTHON_PACKAGES[@]}"; do
    if python3 -c "import ${pkg/_/.}" &> /dev/null; then
        echo -e "${GREEN}✓${NC} Python: $pkg instalado"
    else
        echo -e "${YELLOW}⚠${NC} Python: $pkg NO instalado"
        echo -e "   ${YELLOW}Instala con:${NC} pip3 install $pkg"
        ((WARNINGS++))
    fi
done

# ===========================================================================
# 5. Verificar conectividad con clientes
# ===========================================================================
echo -e "\n${YELLOW}[5/6] Verificando conectividad con clientes...${NC}"

# Encontrar inventario
INVENTORY=""
for inv in "${INVENTORY_FILES[@]}"; do
    if [ -f "$inv" ]; then
        INVENTORY="$inv"
        break
    fi
done

if [ -n "$INVENTORY" ]; then
    # Probar Ubuntu/Linux
    echo -e "\n${BLUE}Probando conectividad Linux:${NC}"
    if ansible linux_clients -i "$INVENTORY" -m ping --one-line &> /dev/null; then
        echo -e "${GREEN}✓${NC} Clientes Linux accesibles"
    else
        echo -e "${YELLOW}⚠${NC} No se pudo conectar a clientes Linux"
        echo -e "   ${YELLOW}Verifica:${NC} SSH, credenciales, hosts en inventario"
        ((WARNINGS++))
    fi
    
    # Probar Windows
    echo -e "\n${BLUE}Probando conectividad Windows:${NC}"
    if ansible windows_clients -i "$INVENTORY" -m win_ping --one-line &> /dev/null; then
        echo -e "${GREEN}✓${NC} Clientes Windows accesibles"
    else
        echo -e "${YELLOW}⚠${NC} No se pudo conectar a clientes Windows"
        echo -e "   ${YELLOW}Verifica:${NC} WinRM habilitado, credenciales, hosts en inventario"
        ((WARNINGS++))
    fi
else
    echo -e "${YELLOW}⚠${NC} No hay inventario, omitiendo prueba de conectividad"
    ((WARNINGS++))
fi

# ===========================================================================
# 6. Verificar conectividad con Zentyal
# ===========================================================================
echo -e "\n${YELLOW}[6/6] Verificando servidor Zentyal...${NC}"

ZENTYAL_IP="192.168.1.10"

if ping -c 1 -W 2 "$ZENTYAL_IP" &> /dev/null; then
    echo -e "${GREEN}✓${NC} Zentyal ($ZENTYAL_IP) es accesible"
    
    # Verificar DNS
    if nslookup gamecenter.lan "$ZENTYAL_IP" &> /dev/null; then
        echo -e "${GREEN}✓${NC} DNS en Zentyal responde correctamente"
    else
        echo -e "${YELLOW}⚠${NC} DNS en Zentyal no responde para gamecenter.lan"
        ((WARNINGS++))
    fi
else
    echo -e "${YELLOW}⚠${NC} Zentyal ($ZENTYAL_IP) NO es accesible"
    echo -e "   ${YELLOW}Verifica:${NC} Zentyal está encendido y en la red"
    ((WARNINGS++))
fi

# ===========================================================================
# RESUMEN FINAL
# ===========================================================================
echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}Resumen de Verificación${NC}"
echo -e "${BLUE}========================================${NC}"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "\n${GREEN}✓ TODO OK - Listo para ejecutar el playbook${NC}\n"
    echo -e "${BLUE}Ejecuta:${NC}"
    echo -e "  ansible-playbook -i $INVENTORY playbooks/configure_clients.yml\n"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "\n${YELLOW}⚠ Hay $WARNINGS advertencias - Puedes ejecutar pero revisa los warnings${NC}\n"
    echo -e "${BLUE}Ejecuta:${NC}"
    echo -e "  ansible-playbook -i $INVENTORY playbooks/configure_clients.yml\n"
    exit 0
else
    echo -e "\n${RED}✗ Hay $ERRORS errores que debes corregir primero${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠ También hay $WARNINGS advertencias${NC}"
    fi
    echo -e "\n${YELLOW}Revisa los mensajes anteriores y corrige los errores marcados con ✗${NC}\n"
    exit 1
fi
