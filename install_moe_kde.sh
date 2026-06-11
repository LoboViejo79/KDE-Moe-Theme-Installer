#!/usr/bin/env bash
set -Eeuo pipefail

# Moe / MoeDark KDE Plasma Installer
# Compatible con KDE Plasma en Wayland/X11 para Arch, CachyOS, Manjaro, Debian, Ubuntu, Linux Mint, Fedora y derivados.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$SCRIPT_DIR/theme_files"
KVANTUM_SOURCE_DIR="$SCRIPT_DIR/Kvantum"

COLOR_DIR="$HOME/.local/share/color-schemes"
LOOKFEEL_DIR="$HOME/.local/share/plasma/look-and-feel"
KVANTUM_DIR="$HOME/.config/Kvantum"
TMP_DIR="$(mktemp -d)"

DISTRO_ID="unknown"
DISTRO_LIKE=""
PKG_MANAGER="unknown"

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

bold='\033[1m'; green='\033[1;32m'; blue='\033[1;34m'; yellow='\033[1;33m'; red='\033[1;31m'; reset='\033[0m'
log() { echo -e "${green}✔${reset} $*"; }
info() { echo -e "${blue}ℹ${reset} $*"; }
warn() { echo -e "${yellow}⚠${reset} $*"; }
err() { echo -e "${red}✘${reset} $*"; }

pause() { read -rp "Presioná Enter para continuar..." _; }

need_file() {
  [[ -f "$1" ]] || { err "No se encontró el archivo requerido: $1"; exit 1; }
}

command_exists() { command -v "$1" >/dev/null 2>&1; }

print_header() {
  clear 2>/dev/null || true
  cat <<'BANNER'
╔══════════════════════════════════════════════╗
║        Instalador Moe / MoeDark KDE          ║
║          Plasma 6 / Wayland friendly         ║
╚══════════════════════════════════════════════╝
BANNER
  echo
}

detect_distro() {
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_LIKE="${ID_LIKE:-}"
  fi

  if command_exists pacman; then
    PKG_MANAGER="pacman"
  elif command_exists dnf; then
    PKG_MANAGER="dnf"
  elif command_exists apt; then
    PKG_MANAGER="apt"
  else
    PKG_MANAGER="unknown"
  fi

  info "Distribución detectada: $DISTRO_ID ${DISTRO_LIKE:+($DISTRO_LIKE)}"
  info "Gestor de paquetes detectado: $PKG_MANAGER"
}

validate_files() {
  need_file "$THEME_DIR/Moe.colors.tar.gz"
  need_file "$THEME_DIR/Moe.colorscheme"
  need_file "$THEME_DIR/Moe.tar.gz"
  need_file "$THEME_DIR/MoeDark.colors.tar.gz"
  need_file "$THEME_DIR/MoeDark.colorscheme"
  need_file "$KVANTUM_SOURCE_DIR/Moe/Moe.kvconfig"
  need_file "$KVANTUM_SOURCE_DIR/Moe/Moe.svg"
  need_file "$KVANTUM_SOURCE_DIR/MoeDark/MoeDark.kvconfig"
  need_file "$KVANTUM_SOURCE_DIR/MoeDark/MoeDark.svg"
}

package_installed() {
  local pkg="$1"
  case "$PKG_MANAGER" in
    pacman) pacman -Q "$pkg" >/dev/null 2>&1 ;;
    dnf) rpm -q "$pkg" >/dev/null 2>&1 ;;
    apt) dpkg -s "$pkg" >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

install_packages() {
  local packages=("$@")
  (( ${#packages[@]} == 0 )) && return 0

  case "$PKG_MANAGER" in
    pacman)
      sudo pacman -S --needed "${packages[@]}"
      ;;
    dnf)
      sudo dnf install -y "${packages[@]}"
      ;;
    apt)
      sudo apt update
      for pkg in "${packages[@]}"; do
        sudo apt install -y "$pkg" || warn "No se pudo instalar $pkg; puede tener otro nombre en tu versión de Debian/Ubuntu."
      done
      ;;
    *)
      warn "No pude instalar paquetes automáticamente porque no reconozco el gestor de paquetes."
      return 1
      ;;
  esac
}

install_deps() {
  echo
  info "Verificando dependencias para KDE/Kvantum..."

  local candidates=()
  case "$PKG_MANAGER" in
    pacman)
      candidates=(kvantum qt5ct qt6ct plasma-workspace kde-cli-tools)
      ;;
    dnf)
      candidates=(kvantum qt5ct qt6ct plasma-workspace kde-cli-tools)
      ;;
    apt)
      candidates=(qt-style-kvantum qt5-style-kvantum qt5-style-kvantum-themes qt5ct qt6ct plasma-workspace kde-cli-tools)
      ;;
    *)
      warn "Instalación automática no disponible. Instalá manualmente: kvantum, qt5ct, qt6ct y herramientas KDE."
      return 0
      ;;
  esac

  local missing=()
  for pkg in "${candidates[@]}"; do
    package_installed "$pkg" || missing+=("$pkg")
  done

  if (( ${#missing[@]} == 0 )); then
    log "Dependencias principales ya instaladas."
    return 0
  fi

  warn "Faltan o no se detectaron estos paquetes: ${missing[*]}"
  echo "En algunas distros puede cambiar el nombre del paquete. Si alguno falla, instalalo manualmente."
  read -rp "¿Querés intentar instalarlos ahora? [S/n]: " ans
  ans="${ans:-S}"
  if [[ "$ans" =~ ^[sS]$ ]]; then
    if ! install_packages "${missing[@]}"; then
      warn "No se pudieron instalar todas las dependencias automáticamente."
      warn "Continuo con la instalación del tema. Luego podés instalar Kvantum Manager manualmente."
    fi
  else
    warn "Se omitió la instalación automática de dependencias."
  fi
}

install_color_scheme() {
  local theme="$1"
  mkdir -p "$COLOR_DIR"

  case "$theme" in
    Moe)
      cp -f "$THEME_DIR/Moe.colorscheme" "$COLOR_DIR/Moe.colors"
      tar -xzf "$THEME_DIR/Moe.colors.tar.gz" -C "$TMP_DIR"
      find "$TMP_DIR" -maxdepth 2 -type f \( -name 'Moe.colors' -o -name 'Moe.colorscheme' \) -exec cp -f {} "$COLOR_DIR/" \;
      ;;
    MoeDark)
      cp -f "$THEME_DIR/MoeDark.colorscheme" "$COLOR_DIR/MoeDark.colors"
      tar -xzf "$THEME_DIR/MoeDark.colors.tar.gz" -C "$TMP_DIR"
      find "$TMP_DIR" -maxdepth 2 -type f \( -name 'MoeDark.colors' -o -name 'MoeDark.colorscheme' \) -exec cp -f {} "$COLOR_DIR/" \;
      ;;
  esac

  log "Esquema de color instalado: $theme"
}

install_global_theme() {
  local theme="$1"
  mkdir -p "$LOOKFEEL_DIR"

  case "$theme" in
    Moe)
      tar -xzf "$THEME_DIR/Moe.tar.gz" -C "$TMP_DIR"
      if [[ -d "$TMP_DIR/Moe" ]]; then
        rm -rf "$LOOKFEEL_DIR/Moe"
        cp -a "$TMP_DIR/Moe" "$LOOKFEEL_DIR/"
        log "Tema global instalado: Moe"
      else
        warn "No encontré la carpeta Moe dentro de Moe.tar.gz."
      fi
      ;;
    MoeDark)
      # El paquete original no trae un tema global MoeDark separado.
      # Se instala Moe como tema global base y se aplica MoeDark como esquema de color.
      if [[ ! -d "$LOOKFEEL_DIR/Moe" ]]; then
        tar -xzf "$THEME_DIR/Moe.tar.gz" -C "$TMP_DIR"
        [[ -d "$TMP_DIR/Moe" ]] && cp -a "$TMP_DIR/Moe" "$LOOKFEEL_DIR/"
      fi
      log "MoeDark usa el tema global Moe como base + colores oscuros."
      ;;
  esac
}

install_kvantum_theme() {
  local theme="$1"
  mkdir -p "$KVANTUM_DIR"

  if [[ -d "$KVANTUM_SOURCE_DIR/$theme" ]]; then
    rm -rf "$KVANTUM_DIR/$theme"
    cp -a "$KVANTUM_SOURCE_DIR/$theme" "$KVANTUM_DIR/"
    log "Tema Kvantum instalado: $theme"
  else
    warn "No encontré el tema Kvantum $theme en el paquete."
  fi
}

install_theme() {
  local theme="$1"
  echo
  info "Instalando $theme..."
  install_color_scheme "$theme"
  install_global_theme "$theme"
  install_kvantum_theme "$theme"
}

refresh_kde() {
  echo
  info "Actualizando caché de KDE..."
  kbuildsycoca6 >/dev/null 2>&1 || kbuildsycoca5 >/dev/null 2>&1 || true
  log "Caché KDE actualizada o marcada para actualizar."
}

apply_kvantum() {
  local theme="$1"

  if command_exists kvantummanager; then
    # Kvantum no siempre permite aplicar de forma no interactiva en todas las versiones.
    if command_exists kvantumpreview; then
      true
    fi
    mkdir -p "$HOME/.config/Kvantum"
    cat > "$HOME/.config/Kvantum/kvantum.kvconfig" <<KVCONF
[General]
theme=$theme
KVCONF
    log "Kvantum configurado para usar: $theme"
  else
    warn "Kvantum Manager no está instalado o no está en PATH. Abrilo luego con: kvantummanager"
  fi
}

activate_theme() {
  local theme="$1"
  echo
  info "Activando $theme..."

  if command_exists lookandfeeltool; then
    lookandfeeltool -a Moe >/dev/null 2>&1 || warn "No se pudo aplicar automáticamente el tema global Moe."
  else
    warn "No encontré lookandfeeltool. Activá el tema global desde Preferencias del sistema."
  fi

  if command_exists plasma-apply-colorscheme; then
    plasma-apply-colorscheme "$theme" >/dev/null 2>&1 \
      || plasma-apply-colorscheme "$theme.colors" >/dev/null 2>&1 \
      || warn "No se pudo aplicar automáticamente el esquema de color $theme."
  else
    warn "No encontré plasma-apply-colorscheme. Activá los colores desde Preferencias del sistema."
  fi

  apply_kvantum "$theme"
  refresh_kde
  log "Activación finalizada. Si no ves cambios completos, cerrá sesión y volvé a entrar."
}

manual_help() {
  cat <<EOF_HELP

${bold}Instalación manual si tu distro no permite instalar dependencias automáticamente:${reset}

Arch / CachyOS / Manjaro:
  sudo pacman -S kvantum qt5ct qt6ct plasma-workspace kde-cli-tools

Fedora:
  sudo dnf install kvantum qt5ct qt6ct plasma-workspace kde-cli-tools

Debian / Ubuntu / Linux Mint:
  sudo apt update
  sudo apt install kvantum qt5ct qt6ct plasma-workspace kde-cli-tools

Luego abrí:
  kvantummanager

Y seleccioná:
  Moe      para modo claro
  MoeDark  para modo oscuro

EOF_HELP
}

show_menu() {
  while true; do
    print_header
    echo "1) Instalar Moe claro"
    echo "2) Instalar MoeDark oscuro"
    echo "3) Instalar ambos"
    echo "4) Activar Moe claro"
    echo "5) Activar MoeDark oscuro"
    echo "6) Instalar/validar dependencias KDE + Kvantum"
    echo "7) Ver ayuda de instalación manual"
    echo "0) Salir"
    echo
    read -rp "Elegí una opción: " opt

    case "$opt" in
      1) install_deps; install_theme Moe; refresh_kde; pause ;;
      2) install_deps; install_theme MoeDark; refresh_kde; pause ;;
      3) install_deps; install_theme Moe; install_theme MoeDark; refresh_kde; pause ;;
      4) activate_theme Moe; pause ;;
      5) activate_theme MoeDark; pause ;;
      6) install_deps; pause ;;
      7) manual_help; pause ;;
      0) log "Listo."; exit 0 ;;
      *) warn "Opción inválida."; sleep 1 ;;
    esac
  done
}

main() {
  validate_files
  detect_distro
  show_menu
}

main "$@"
