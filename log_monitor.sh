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

set -euo pipefail

LOG_DIRS=("/var/log")
PATTERNS=("ERROR" "CRITICAL" "Failed password" "authentication failure")
STATE_FILE="$HOME/.maintenance/last_check"
ALERT_LOG="$HOME/.maintenance/log_monitor.log"

mkdir -p "$(dirname "$STATE_FILE")"
touch "$STATE_FILE" "$ALERT_LOG"

LAST_RUN=$(cat "$STATE_FILE" 2>/dev/null || echo 0)
NOW=$(date +%s)

log(){ echo "$(date) [INFO] $*" | tee -a "$ALERT_LOG"; }

log "Checking logs modified since last run..."

while IFS= read -r file; do
  [[ "$file" =~ \.gz$ ]] && continue
  if [ "$(stat -c %Y "$file")" -ge "$LAST_RUN" ]; then
    for pat in "${PATTERNS[@]}"; do
      if grep -q "$pat" "$file"; then
        log "⚠ Found '$pat' in $file"
      fi
    done
  fi
done < <(find "${LOG_DIRS[@]}" -type f -name "*.log" -print)

echo "$NOW" > "$STATE_FILE"
log "Log monitoring finished."
