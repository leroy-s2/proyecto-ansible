# 📚 Índice de Documentación

Bienvenido a la documentación del proyecto **ansible-opnsense** para automatización de infraestructura.

---

## 🚀 Inicio Rápido

Si es tu primera vez aquí, sigue este orden:

1. **[RESUMEN.md](RESUMEN.md)** - 🎉 Resumen ejecutivo y visión general
2. **[README_CONFIGURACION.md](README_CONFIGURACION.md)** - 🚀 Guía de inicio rápido (15 min)
3. **[../README.md](../README.md)** - 📖 README principal del proyecto

---

## 📖 Documentación Completa

### Para Principiantes

| Archivo | Descripción | Tiempo |
|---------|-------------|--------|
| **[RESUMEN.md](RESUMEN.md)** | Resumen ejecutivo y cambios | 5 min |
| **[README_CONFIGURACION.md](README_CONFIGURACION.md)** | Guía paso a paso | 15 min |
| **[QUICKSTART_CLIENTS.md](QUICKSTART_CLIENTS.md)** | ⭐ Guía rápida clientes (Dominio + Veyon) | 5 min |
| **[SETUP_GUIDE.md](SETUP_GUIDE.md)** | Guía completa con detalles | 30 min |

### Para Usuarios Avanzados

| Archivo | Descripción | Uso |
|---------|-------------|-----|
| **[COMMANDS.md](COMMANDS.md)** | Referencia rápida de comandos | Consulta rápida |
| **[CONFIGURE_CLIENTS.md](CONFIGURE_CLIENTS.md)** | ⭐ Doc completa clientes (troubleshooting) | Referencia técnica |
| **[ARQUITECTURA.md](ARQUITECTURA.md)** | Diagramas y arquitectura | Comprensión técnica |
| **[MIGRACION.md](MIGRACION.md)** | Detalles de la reorganización | Referencia |

---

## 🗂️ Por Tema

### Instalación y Configuración

- [SETUP_GUIDE.md](SETUP_GUIDE.md) - Instalación completa
- [README_CONFIGURACION.md](README_CONFIGURACION.md) - Setup rápido

### ⭐ Configuración de Clientes

- [QUICKSTART_CLIENTS.md](QUICKSTART_CLIENTS.md) - Guía rápida (5 min)
- [CONFIGURE_CLIENTS.md](CONFIGURE_CLIENTS.md) - Documentación completa
- **Playbook:** `playbooks/configure_clients.yml`
- **Script de verificación:** `check_requirements.sh`

### Uso y Comandos

- [COMMANDS.md](COMMANDS.md) - Todos los comandos útiles
- [../README.md](../README.md#-uso) - Sección de uso en README

### Arquitectura y Diseño

- [ARQUITECTURA.md](ARQUITECTURA.md) - Diagramas de red y flujos
- [RESUMEN.md](RESUMEN.md#-antes-vs-después) - Estructura del proyecto

### Troubleshooting

- [SETUP_GUIDE.md](SETUP_GUIDE.md#-troubleshooting) - Solución de problemas
- [MIGRACION.md](MIGRACION.md#️-notas-importantes) - Notas importantes

---

## 🎯 Por Componente

### OPNsense (Router/Firewall)

- **Playbook:** `playbooks/opnsense/opnsense.yml`
- **Variables:** `group_vars/opnsense/`
- **Documentación:**
  - [ARQUITECTURA.md - Flujo DNS](ARQUITECTURA.md#flujo-de-dns)
  - [README_CONFIGURACION.md - OPNsense](README_CONFIGURACION.md#1️⃣-opnsense-routerfirewall)

### Zentyal (Active Directory + DNS)

- **Playbook:** `playbooks/zentyal/zentyal_setup.yml`
- **Variables:** `group_vars/zentyal/all.yml`
- **Documentación:**
  - [RESUMEN.md - Zentyal](RESUMEN.md#-zentyal-active-directory--dns)
  - [../README.md - Zentyal](../README.md#2️⃣-zentyal-active-directory--dns)

### Clientes Ubuntu

- **Playbook:** `playbooks/clients/ubuntu_setup.yml`
- **Variables:** `group_vars/clients/ubuntu.yml`
- **Documentación:**
  - [RESUMEN.md - Ubuntu](RESUMEN.md#-clientes-ubuntu)
  - [../README.md - Ubuntu](../README.md#3️⃣-clientes-ubuntu)

### Clientes Windows

- **Playbook:** `playbooks/clients/windows_setup.yml`
- **Variables:** `group_vars/clients/windows.yml`
- **Documentación:**
  - [RESUMEN.md - Windows](RESUMEN.md#-clientes-windows)
  - [../README.md - Windows](../README.md#4️⃣-clientes-windows)

---

## 🔍 Búsqueda Rápida

### ¿Cómo...?

| Pregunta | Respuesta en |
|----------|--------------|
| ¿Cómo instalo el proyecto? | [SETUP_GUIDE.md](SETUP_GUIDE.md) |
| ¿Cómo ejecuto un playbook? | [COMMANDS.md](COMMANDS.md) |
| ¿Cómo configuro credenciales? | [SETUP_GUIDE.md - Credenciales](SETUP_GUIDE.md#2-configurar-credenciales-de-api-en-opnsense) |
| ¿Cómo uso Ansible Vault? | [../README.md - Seguridad](../README.md#-seguridad) |
| ¿Cómo personalizo variables? | [SETUP_GUIDE.md - Variables](SETUP_GUIDE.md#2-revisar-las-variables-5-min) |
| ¿Cómo soluciono errores? | [SETUP_GUIDE.md - Troubleshooting](SETUP_GUIDE.md#-troubleshooting) |

### ¿Qué es...?

| Concepto | Explicación en |
|----------|----------------|
| ¿Qué es OPNsense? | [ARQUITECTURA.md](ARQUITECTURA.md) |
| ¿Qué es Zentyal? | [../README.md - Zentyal](../README.md#2️⃣-zentyal-active-directory--dns) |
| ¿Qué hace el playbook maestro? | [RESUMEN.md - Playbook Maestro](RESUMEN.md#-playbook-maestro) |
| ¿Qué son los group_vars? | [MIGRACION.md - Variables](MIGRACION.md#-variables-organizadas-por-proyecto) |
| ¿Qué cambió en el proyecto? | [MIGRACION.md](MIGRACION.md) |

---

## 📋 Checklists

### Checklist de Instalación

Ver: [SETUP_GUIDE.md - Checklist](SETUP_GUIDE.md#-checklist-de-verificación)

### Checklist de Post-Configuración

Ver: [ARQUITECTURA.md - Verificación](ARQUITECTURA.md#-checklist)

---

## 🆘 ¿Necesitas Ayuda?

1. 🔍 **Busca en este índice** el tema que necesitas
2. 📖 **Lee el archivo correspondiente**
3. 💡 **Consulta la sección de troubleshooting** en SETUP_GUIDE.md
4. 🔧 **Ejecuta comandos con verbose** (`-vv`) para más información

---

## 📝 Convenciones

| Símbolo | Significado |
|---------|-------------|
| ✅ | Completado o recomendado |
| ⚠️ | Advertencia o configuración manual |
| ❌ | No recomendado o eliminado |
| 🌟 | Importante o destacado |
| ⭐ | Nuevo en esta versión |

---

## 🔄 Última Actualización

Este índice se actualizó el: **Noviembre 2, 2025**

---

**¿Listo para empezar? → [RESUMEN.md](RESUMEN.md) o [README_CONFIGURACION.md](README_CONFIGURACION.md)**
