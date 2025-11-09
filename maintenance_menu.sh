#!/bin/bash
LOGFILE="$HOME/maintenance_suite/maintenance_suite.log"

# Function to log messages
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOGFILE"
}

# Function to handle errors and stop the script
error_exit() {
    log_message "ERROR: $1"
    exit 1
}

# Trap any unexpected error
trap 'error_exit "Unexpected error occurred on line $LINENO."' ERR

#!/usr/bin/env bash
set -euo pipefail

SCRIPTS_DIR="$HOME/capstone/scripts"

menu() {
  clear
  echo "===== SYSTEM MAINTENANCE SUITE ====="
  echo "1) Run Backup"
  echo "2) Run Update & Cleanup"
  echo "3) Run Log Monitor"
  echo "4) Run All"
  echo "5) Install Cron Jobs"
  echo "6) Exit"
}

run_backup() { "$SCRIPTS_DIR/backup.sh"; }
run_update() { "$SCRIPTS_DIR/update_cleanup.sh"; }
run_log() { "$SCRIPTS_DIR/log_monitor.sh"; }

install_crons() {
  (crontab -l 2>/dev/null; echo "30 2 * * * $SCRIPTS_DIR/backup.sh >/dev/null 2>&1") | crontab -
  (crontab -l 2>/dev/null; echo "*/30 * * * * $SCRIPTS_DIR/log_monitor.sh >/dev/null 2>&1") | crontab -
  echo "Cron jobs installed successfully!"
}

while true; do
  menu
  read -rp "Choose option: " ch
  case "$ch" in
    1) run_backup ;;
    2) run_update ;;
    3) run_log ;;
    4) run_backup; run_update; run_log ;;
    5) install_crons ;;
    6) echo "Goodbye!"; exit 0 ;;
    *) echo "Invalid choice!" ;;
  esac
  read -rp "Press Enter to continue..."
done

