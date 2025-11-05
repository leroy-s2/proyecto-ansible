# 🎭 Guía de Roles: Ansible vs Zentyal

Esta guía aclara la **confusión más común** al trabajar con Ansible y Zentyal: la palabra **"rol"** significa cosas diferentes.

---

## 🤔 La Confusión: "Rol" tiene DOS significados

| Concepto | Ubicación | Qué es | Ejemplo |
|----------|-----------|--------|---------|
| **Rol de Ansible** | `roles/` | Código de tareas (CÓMO) | `roles/zentyal/tasks/` |
| **Rol de Zentyal** | `group_vars/` o `host_vars/` | Datos de permisos (QUÉ) | `GameAdmins`, `Gamers` |

---

## 📦 1. Rol de Ansible: Kit de Tareas (CÓMO)

### ¿Qué es?

Un **rol de Ansible** es una carpeta con **instrucciones de automatización** para realizar una tarea específica.

**Piénsalo como:** Un "especialista" que sabe hacer UNA cosa muy bien.

### Ejemplo de Estructura

```
roles/
├── zentyal/                    # Rol: "Especialista en Zentyal"
│   ├── tasks/
│   │   ├── main.yml           # 👷 CÓMO instalar Zentyal
│   │   ├── users.yml          # 👷 CÓMO crear usuarios
│   │   └── shares.yml         # 👷 CÓMO crear carpetas compartidas
│   ├── templates/
│   │   └── smb.conf.j2        # Plantilla de configuración
│   └── defaults/
│       └── main.yml           # Valores por defecto
│
├── windows_client/             # Rol: "Especialista en Windows"
│   ├── tasks/
│   │   ├── main.yml           # 👷 CÓMO unir al dominio
│   │   └── software.yml       # 👷 CÓMO instalar programas
│   └── ...
│
└── ubuntu_client/              # Rol: "Especialista en Ubuntu"
    ├── tasks/
    │   ├── main.yml           # 👷 CÓMO configurar Ubuntu
    │   └── domain.yml         # 👷 CÓMO unir al dominio
    └── ...
```

### Ejemplo de Código (Rol de Ansible)

**Archivo: `roles/zentyal/tasks/users.yml`**

```yaml
---
# Este archivo define CÓMO crear usuarios
# Lee los datos desde las variables

- name: Crear grupos en Zentyal
  shell: |
    samba-tool group add "{{ item.name }}" --description="{{ item.description | default('') }}"
  loop: "{{ zentyal_groups }}"
  when: zentyal_groups is defined
  ignore_errors: yes

- name: Crear usuarios en Zentyal
  shell: |
    samba-tool user create "{{ item.username }}" "{{ item.password }}" \
      --given-name="{{ item.first_name }}" \
      --surname="{{ item.last_name }}"
  loop: "{{ zentyal_users }}"
  when: zentyal_users is defined

- name: Agregar usuarios a grupos
  shell: |
    samba-tool group addmembers "{{ item.1 }}" "{{ item.0.username }}"
  with_subelements:
    - "{{ zentyal_users }}"
    - groups
  when: zentyal_users is defined
```

**📝 Nota:** Este archivo **NO define** quiénes son `GameAdmins` o `profesor-fernando`. Solo define **cómo** crearlos.

---

## 👥 2. Rol de Zentyal: Permisos de Usuario (QUÉ)

### ¿Qué es?

Un **rol de Zentyal** (como `GameAdmins`, `Gamers`) es un **grupo de permisos** en tu Active Directory.

**Piénsalo como:** Una "etiqueta" que le pones a un usuario para darle acceso a cosas.

### ¿Dónde se Define?

Se define como **datos** en archivos de variables:

- `group_vars/zentyal/all.yml` - Para todo el grupo de servidores Zentyal
- `host_vars/zentyal-server.yml` - Para un servidor específico

### Ejemplo de Variables (Roles de Zentyal)

**Archivo: `group_vars/zentyal/all.yml`**

```yaml
---
# ============================================================================
# Configuración de Zentyal - DATOS (QUÉ crear)
# ============================================================================

zentyal_domain: "gamecenter.lan"
zentyal_netbios_name: "GAMECENTER"

# ============================================================================
# GRUPOS (Roles de Zentyal)
# ============================================================================

zentyal_groups:
  - name: "GameAdmins"
    description: "Administradores del Centro de Gaming"
  
  - name: "Gamers"
    description: "Jugadores con acceso limitado"
  
  - name: "Profesores"
    description: "Personal docente"

# ============================================================================
# USUARIOS
# ============================================================================

zentyal_users:
  # Administradores
  - username: "profesor-fernando"
    first_name: "Fernando"
    last_name: "Asin"
    password: "{{ vault_password_fernando }}"  # Usar Ansible Vault
    groups:
      - "GameAdmins"
      - "Profesores"
    email: "fernando@gamecenter.lan"
  
  - username: "admin-juan"
    first_name: "Juan"
    last_name: "Lopez"
    password: "{{ vault_password_juan }}"
    groups:
      - "GameAdmins"
  
  # Jugadores
  - username: "gamer_01"
    first_name: "PC"
    last_name: "G.C-01"
    password: "{{ vault_password_gamers }}"  # Misma password para todos
    groups:
      - "Gamers"
  
  - username: "gamer_02"
    first_name: "PC"
    last_name: "G.C-02"
    password: "{{ vault_password_gamers }}"
    groups:
      - "Gamers"

# ============================================================================
# CARPETAS COMPARTIDAS (Shares)
# ============================================================================

zentyal_shares:
  - name: "Juegos"
    path: "/home/samba/shares/Juegos"
    description: "Biblioteca de Juegos"
    guest_access: no
    acl:
      - type: "group"
        name: "GameAdmins"
        permission: "read-write"
      - type: "group"
        name: "Gamers"
        permission: "read-only"
  
  - name: "Documentos"
    path: "/home/samba/shares/Documentos"
    description: "Documentos compartidos"
    acl:
      - type: "group"
        name: "GameAdmins"
        permission: "read-write"
      - type: "group"
        name: "Profesores"
        permission: "read-write"
      - type: "group"
        name: "Gamers"
        permission: "read-only"
  
  - name: "Admin"
    path: "/home/samba/shares/Admin"
    description: "Solo administradores"
    acl:
      - type: "group"
        name: "GameAdmins"
        permission: "read-write"
```

---

## 🔄 3. Cómo se Conectan

```
┌─────────────────────────────────────────────────────────────┐
│  1. DATOS (QUÉ)                                             │
│     group_vars/zentyal/all.yml                              │
│                                                             │
│     zentyal_users:                                          │
│       - username: "profesor-fernando"                       │
│         groups: ["GameAdmins"]                              │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          │ Ansible lee las variables
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│  2. PLAYBOOK (ORQUESTADOR)                                  │
│     playbooks/zentyal/zentyal_setup.yml                     │
│                                                             │
│     - hosts: zentyal_servers                                │
│       roles:                                                │
│         - zentyal                                           │
└─────────────────────────┬───────────────────────────────────┘
                          │
                          │ Ejecuta el rol
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│  3. ROL (CÓMO)                                              │
│     roles/zentyal/tasks/users.yml                           │
│                                                             │
│     - name: Crear usuarios                                  │
│       shell: samba-tool user create {{ item.username }} ... │
│       loop: "{{ zentyal_users }}"                           │
└─────────────────────────────────────────────────────────────┘
```

---

## 📂 4. Estructura Completa del Proyecto

```
proyecto/
│
├── group_vars/                    # 📊 DATOS (QUÉ)
│   ├── zentyal/
│   │   └── all.yml               # ⭐ Aquí defines tus roles de Zentyal
│   │                             #    (GameAdmins, Gamers, etc.)
│   ├── clients/
│   │   ├── ubuntu.yml
│   │   └── windows.yml
│   └── all/
│       └── vault.yml             # 🔒 Contraseñas encriptadas
│
├── roles/                         # 🛠️ CÓDIGO (CÓMO)
│   ├── zentyal/                  # ⭐ Rol de Ansible para Zentyal
│   │   ├── tasks/
│   │   │   ├── main.yml          # Tarea principal
│   │   │   ├── install.yml       # Instalar Zentyal
│   │   │   ├── domain.yml        # Configurar dominio
│   │   │   ├── users.yml         # Crear usuarios/grupos
│   │   │   └── shares.yml        # Crear carpetas compartidas
│   │   ├── handlers/
│   │   │   └── main.yml          # Reiniciar servicios
│   │   ├── templates/
│   │   │   └── smb.conf.j2       # Configuración Samba
│   │   └── defaults/
│   │       └── main.yml          # Valores por defecto
│   │
│   ├── ubuntu_client/
│   │   └── ...
│   └── windows_client/
│       └── ...
│
├── playbooks/                     # 🎬 ORQUESTADORES
│   ├── site.yml                  # Ejecuta todo
│   ├── zentyal/
│   │   └── zentyal_setup.yml     # Llama al rol zentyal
│   └── clients/
│       ├── ubuntu_setup.yml
│       └── windows_setup.yml
│
└── inventories/                   # 📋 INVENTARIOS
    └── production.yml            # Define qué servidores tienes
```

---

## 🎯 5. Ejemplo Completo de Flujo

### Paso 1: Defines tus roles de Zentyal como DATOS

**`group_vars/zentyal/all.yml`**

```yaml
zentyal_groups:
  - name: "GameAdmins"

zentyal_users:
  - username: "profesor-fernando"
    groups: ["GameAdmins"]
```

### Paso 2: Creas el rol de Ansible (CÓDIGO)

**`roles/zentyal/tasks/users.yml`**

```yaml
- name: Crear grupos
  shell: samba-tool group add "{{ item.name }}"
  loop: "{{ zentyal_groups }}"

- name: Crear usuarios
  shell: samba-tool user create "{{ item.username }}" "{{ item.password }}"
  loop: "{{ zentyal_users }}"
```

### Paso 3: Creas el playbook (ORQUESTADOR)

**`playbooks/zentyal/zentyal_setup.yml`**

```yaml
- hosts: zentyal_servers
  roles:
    - zentyal
```

### Paso 4: Ejecutas

```bash
ansible-playbook -i inventories/production.yml playbooks/zentyal/zentyal_setup.yml
```

---

## ✅ Checklist para Organizar tus Roles

- [ ] ¿Tienes carpetas `roles/` para tus tareas de automatización?
- [ ] ¿Tienes `group_vars/zentyal/` para definir tus grupos/usuarios?
- [ ] ¿Separaste DATOS (variables) de CÓDIGO (tareas)?
- [ ] ¿Usas Ansible Vault para contraseñas sensibles?

---

## 🔒 Seguridad: Encriptar Contraseñas

**Crear vault:**

```bash
ansible-vault create group_vars/all/vault.yml
```

**Contenido del vault:**

```yaml
vault_password_fernando: "MiPasswordSecreta123!"
vault_password_juan: "OtraPasswordSecreta456!"
vault_password_gamers: "PasswordParaGamers789!"
```

**Usar en playbook:**

```bash
ansible-playbook ... --ask-vault-pass
```

---

## 📚 Resumen Final

| Pregunta | Respuesta |
|----------|-----------|
| **¿Dónde van los roles de Zentyal (`GameAdmins`)?** | En `group_vars/zentyal/all.yml` |
| **¿Dónde van los roles de Ansible?** | En `roles/zentyal/tasks/` |
| **¿Cuál es la diferencia?** | Roles de Zentyal = DATOS (qué crear)<br>Roles de Ansible = CÓDIGO (cómo crear) |
| **¿Puedo crear más roles de Zentyal?** | Sí, agrégalos a `zentyal_groups` en variables |
| **¿Necesito crear la carpeta `roles/`?** | Sí, si quieres organizar tu código de Ansible |

---

**Próximo paso:** Crea tu estructura de roles y variables siguiendo esta guía.

📖 Ver también:
- `group_vars/zentyal/all.yml` (ejemplo incluido en el proyecto)
- `roles/zentyal/tasks/main.yml` (si decides usar roles de Ansible)
