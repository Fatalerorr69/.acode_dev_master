#!/usr/bin/env bash
#
# install_starkos_lab.sh — upravený instalační soubor
#
# Vylepšená verze s obsluhou chyb, volitelnou instalací, vlastní ikonou,
# logováním a dynamickou konfigurací sítě pro bezobslužnou instalaci.

set -euo pipefail

# ==============================================================================
# KONFIGURACE - Můžete upravit tyto proměnné
# ==============================================================================
MACHINE="starkos_kali"
BRIDGE="ve-$MACHINE"

# URL ke stažení hlavního souborového systému Kali Linux (rootfs) pro arm64.
# DŮLEŽITÉ: Tuto URL a kontrolní součet nahraďte platnými hodnotami
# z oficiálních stránek Kali Linuxu.
TARBALL_URL="http://downloads.kali.org/kali-images/kali-2024.1/kali-linux-2024.1-live-arm64.tar.xz"
TARBALL_SHA256="zde_bude_aktualni_sha256_z_oficialniho_webu"

# Lokální cesta k souboru MAKEJ Toolkit.
TOOLKIT_PATH="/home/starko/starkos-deb/Toolkit.tar.xz"
TOOLKIT_SHA256="zde_bude_sha256_toolkit_tarballu"

# URL ke stažení ikony pro spouštěcí skript na ploše.
ICON_URL="https://drive.google.com/file/d/18l2RCjDZpCUh2G3YRqkzJnTIUBcmre8-/view?usp=sharing"
ICON_SHA256="zde_bude_sha256_ikony"

# Cesty na hostitelském systému
INSTALL_DIR="/srv"
ROOTFS_DIR="${INSTALL_DIR}/${MACHINE}"
NSPNAP_CONF="/etc/systemd/nspawn/${MACHINE}.nspawn"
START_SCRIPT="/usr/local/bin/start_${MACHINE}.sh"
STOP_SCRIPT="/usr/local/bin/stop_${MACHINE}.sh"
DESKTOP_ICON_DIR="/home/$SUDO_USER/Desktop"
ICON_PATH="/usr/share/icons/hicolor/128x128/apps/starkos.png"
DESKTOP_FILE="${DESKTOP_ICON_DIR}/start_${MACHINE}.desktop"

# Logovací soubor a dočasný adresář
LOG_FILE="/var/log/starkos_install.log"
TEMP_DIR=""
TARBALL_NAME=$(basename "$TARBALL_URL")
TOOLKIT_NAME=$(basename "$TOOLKIT_PATH")

# ==============================================================================
# FUNKCE
# ==============================================================================

# Funkce pro úklid dočasných souborů a adresářů a závěrečné hlášení
cleanup() {
  local exit_code=$?
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    log "⚠️  Došlo k chybě. Provádím úklid dočasného adresáře: $TEMP_DIR"
    rm -rf "$TEMP_DIR"
  fi
  if [ "$exit_code" -eq 0 ]; then
    [ "$USE_DIALOG" = true ] && zenity --info --title="Instalace StarkOS" --text="✅ Instalace dokončena!\n\nPrůběh instalace naleznete v log souboru:\n<b>${LOG_FILE}</b>\n\nNa ploše byla vytvořena ikona 'Spustit StarkOS'."
  else
    [ "$USE_DIALOG" = true ] && zenity --error --title="Chyba instalace" --text="❌ Instalace StarkOS selhala! Bližší detaily naleznete v log souboru:\n<b>${LOG_FILE}</b>"
  fi
  exit "$exit_code"
}

# Funkce pro logování na konzoli i do souboru
log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Funkce pro zobrazení nápovědy
show_help() {
  cat << EOF
Použití: sudo ./install_starkos_lab.sh [možnosti]

Instalační skript pro StarkOS Lab na Raspberry Pi 5.

Možnosti:
  --help, -h          Zobrazí tuto nápovědu.
  --no-dialog         Spustí instalaci bez grafických Zenity dialogů.
  --skip-tools        Přeskočí instalaci užitečných nástrojů (tmux, zsh atd.).
  --skip-toolkit      Přesko...
