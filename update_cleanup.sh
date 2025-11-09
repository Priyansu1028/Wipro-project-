#!/bin/bash
set -euo pipefail
trap 'echo "$(date) [ERROR] Unexpected error at line $LINENO" >> "$LOGFILE"' ERR

LOGFILE="$HOME/.maintenance/update_cleanup.log"
mkdir -p "$(dirname "$LOGFILE")"

log(){ echo "$(date) [INFO] $*" | tee -a "$LOGFILE"; }

log "Starting system update and cleanup..."

if command -v apt-get >/dev/null; then
  PM="apt"
elif command -v dnf >/dev/null; then
  PM="dnf"
elif command -v yum >/dev/null; then
  PM="yum"
elif command -v pacman >/dev/null; then
  PM="pacman"
else
  log "No supported package manager found!"
  exit 1
fi

log "Using package manager: $PM"

case $PM in
  apt)
    sudo apt-get update -y
    sudo apt-get upgrade -y
    sudo apt-get autoremove -y
    sudo apt-get autoclean -y ;;
  dnf)
    sudo dnf upgrade --refresh -y
    sudo dnf autoremove -y ;;
  yum)
    sudo yum update -y
    sudo yum autoremove -y ;;
  pacman)
    sudo pacman -Syu --noconfirm
    sudo pacman -Rns $(pacman -Qtdq 2>/dev/null || true) || true ;;
esac

if command -v journalctl >/dev/null; then
  sudo journalctl --vacuum-time=7d
  log "Cleaned logs older than 7 days."
fi

log "System update and cleanup completed successfully."
