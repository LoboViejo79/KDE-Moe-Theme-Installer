# 🌸 Moe / MoeDark KDE Plasma Installer

![KDE Plasma](https://img.shields.io/badge/KDE-Plasma%206-54a3ff?style=for-the-badge&logo=kde)
![Wayland](https://img.shields.io/badge/Wayland-Compatible-6f42c1?style=for-the-badge&logo=linux)
![Bash](https://img.shields.io/badge/Bash-Installer-4EAA25?style=for-the-badge&logo=gnubash)
![Linux](https://img.shields.io/badge/Linux-Arch%20%7C%20Debian%20%7C%20Fedora-fcc624?style=for-the-badge&logo=linux)

Instalador interactivo para aplicar los temas **Moe** y **MoeDark** en **KDE Plasma**, compatible con sesiones **Wayland** y **X11**.

El script detecta automáticamente la distribución Linux y puede instalar dependencias como **Kvantum Manager**, `qt5ct`, `qt6ct` y herramientas de KDE cuando el sistema lo permite.

---

## ✨ Características

- 🐧 Detección automática de distribución Linux.
- 📦 Soporte para Arch Linux, CachyOS, Manjaro, Debian, Ubuntu, Linux Mint, Fedora y derivados.
- 🌞 Instalación de tema claro **Moe**.
- 🌙 Instalación de tema oscuro **MoeDark**.
- 🎨 Instalación de esquemas de color KDE.
- 🧩 Instalación de temas **Kvantum**.
- 🖱️ Menú interactivo para instalar, activar o consultar ayuda.
- 🛠️ Explicación manual si alguna distro no puede instalar dependencias automáticamente.
- 📁 Instalación por usuario, sin modificar archivos del sistema del tema.

---

## 📂 Estructura del proyecto

```text
moe-installer/
├── install_moe_kde.sh
├── README.md
├── Kvantum/
│   ├── Moe/
│   │   ├── Moe.kvconfig
│   │   └── Moe.svg
│   ├── MoeDark/
│   │   ├── MoeDark.kvconfig
│   │   └── MoeDark.svg
│   ├── Moe-Kvantum.tar.gz
│   └── MoeDark-kvantum.tar.gz
└── theme_files/
    ├── Moe.tar.gz
    ├── Moe.colors.tar.gz
    ├── Moe.colorscheme
    ├── MoeDark.colors.tar.gz
    └── MoeDark.colorscheme
```

---

## 🚀 Instalación rápida

Cloná o descargá el repositorio y ejecutá:

```bash
chmod +x install_moe_kde.sh
./install_moe_kde.sh
```

Luego vas a ver un menú como este:

```text
1) Instalar Moe claro
2) Instalar MoeDark oscuro
3) Instalar ambos
4) Activar Moe claro
5) Activar MoeDark oscuro
6) Instalar/validar dependencias KDE + Kvantum
7) Ver ayuda de instalación manual
0) Salir
```

---

## 🧠 Detección automática de distro

El instalador lee `/etc/os-release` y detecta el gestor de paquetes disponible:

| Familia | Gestor | Distros compatibles |
|---|---:|---|
| Arch | `pacman` | Arch Linux, CachyOS, Manjaro, EndeavourOS, Garuda |
| Fedora | `dnf` | Fedora, Nobara y derivados compatibles |
| Debian | `apt` | Debian, Ubuntu, Linux Mint, KDE Neon y derivados |

> ⚠️ En algunos derivados el nombre exacto de paquetes puede cambiar. Si falla la instalación automática, el script continúa y muestra los comandos manuales.

---

## 📦 Dependencias que intenta instalar

El instalador puede intentar instalar:

```text
kvantum / qt-style-kvantum / qt5-style-kvantum
qt5-style-kvantum-themes
qt5ct
qt6ct
plasma-workspace
kde-cli-tools
```

Estas dependencias permiten usar **Kvantum Manager**, aplicar esquemas de color y activar temas desde KDE Plasma.

---

## 🧩 Instalación manual de Kvantum Manager

### Arch Linux / CachyOS / Manjaro

```bash
sudo pacman -S kvantum qt5ct qt6ct plasma-workspace kde-cli-tools
```

### Fedora

```bash
sudo dnf install kvantum qt5ct qt6ct plasma-workspace kde-cli-tools
```

### Debian / Ubuntu / Linux Mint

```bash
sudo apt update
sudo apt install qt-style-kvantum qt5-style-kvantum qt5-style-kvantum-themes qt5ct qt6ct plasma-workspace kde-cli-tools
```

Después abrí:

```bash
kvantummanager
```

Y seleccioná el tema:

- `Moe` para modo claro.
- `MoeDark` para modo oscuro.

Presioná **Use this theme** para aplicarlo.

---

## 🎨 Rutas donde se instalan los archivos

El script instala todo en el perfil del usuario actual:

| Tipo | Ruta |
|---|---|
| Esquemas de color | `~/.local/share/color-schemes/` |
| Tema global KDE | `~/.local/share/plasma/look-and-feel/` |
| Temas Kvantum | `~/.config/Kvantum/` |

No modifica `/usr/share` ni reemplaza archivos globales del sistema.

---

## 🖥️ Activación manual desde KDE Plasma

Si el script no puede activar el tema automáticamente, podés hacerlo desde KDE:

### Tema global

```text
Preferencias del sistema → Apariencia y estilo → Tema global
```

Seleccioná **Moe**.

### Colores

```text
Preferencias del sistema → Colores y temas → Colores
```

Seleccioná **Moe** o **MoeDark**.

### Kvantum

```bash
kvantummanager
```

Seleccioná **Moe** o **MoeDark** y presioná **Use this theme**.

---

## 🌞 Modo claro y 🌙 modo oscuro

El paquete incluye:

| Modo | Tema |
|---|---|
| 🌞 Claro | `Moe` |
| 🌙 Oscuro | `MoeDark` |

También podés instalar ambos y activar cualquiera desde el menú del script.

---

## 🔄 Reiniciar Plasma si no ves cambios

En KDE Plasma 6 podés reiniciar Plasma con:

```bash
systemctl --user restart plasma-plasmashell
```

También podés cerrar sesión y volver a ingresar.

---

## 🧪 Probado para

- KDE Plasma 6
- Sesión Wayland
- Sesión X11
- CachyOS / Arch Linux
- Distros compatibles con `pacman`, `dnf` o `apt`

---

## 🛟 Solución de problemas

### No abre Kvantum Manager

Instalalo manualmente según tu distro y ejecutá:

```bash
kvantummanager
```

### El tema no cambia completo

Aplicá manualmente:

```text
Preferencias del sistema → Apariencia y estilo → Tema global
Preferencias del sistema → Colores y temas → Colores
```

Después abrí Kvantum Manager y seleccioná el tema correspondiente.

### No funciona en mi distro

El script está preparado para sistemas con `pacman`, `dnf` o `apt`. En otras distros podés instalar los archivos manualmente copiando:

```text
Kvantum/Moe      → ~/.config/Kvantum/Moe
Kvantum/MoeDark  → ~/.config/Kvantum/MoeDark
*.colors         → ~/.local/share/color-schemes/
Moe              → ~/.local/share/plasma/look-and-feel/Moe
```

---

## 📜 Licencia

Este repositorio contiene un instalador Bash y archivos de tema. Verificá la licencia original del tema Moe/MoeDark si vas a redistribuirlo públicamente.

---

## ⭐ Recomendación

Después de instalar, revisá:

```text
Preferencias del sistema → Apariencia y estilo
```

Y ajustá iconos, cursores, decoración de ventanas y fuentes según tu escritorio.
