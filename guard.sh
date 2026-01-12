#!/bin/bash

RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
RESET="\e[0m"

echo
echo -e "${RED} * SYSTEM GUARD REPORT * ${RESET}"
echo "Hostname : $(hostname)"
echo "User     : $USER"
echo "Date     : $(date)"
echo

# CPU Load
echo -e "${YELLOW}CPU Load:${RESET}"
uptime
echo

# Memory Usage
echo -e "${YELLOW}Memory Usage:${RESET}"
free -h
echo

# Disk Usage
echo -e "${YELLOW}Disk Usage:${RESET}"
df -h /
echo

# High CPU Processes
echo -e "${YELLOW}High CPU Processes (>20%)${RESET}"
ps aux --sort=-%cpu | awk 'NR==1 || $3 > 20 {printf "%-10s %-8s %-5s %-5s %s\n", $1, $2, $3, $4, $11}'
echo

# Security Check
echo -e "${YELLOW}Security Check:${RESET}"
FAILED_LOGINS=$(sudo grep "Failed password" /var/log/auth.log | grep "sshd" | wc -l 2>/dev/null)
echo "Failed login attempts : $FAILED_LOGINS"
echo


#!/bin/bash

# =========================
# Configuration
# =========================
LOG="/var/log/auth.log"      # SSH authentication log
STATE="state.dat"            # remembers last processed line
ALERTS="alerts.log"          # stores security alerts
THRESHOLD=3                  # failures required to trigger alert

# =========================
# Initialize state
# =========================
if [ ! -f "$STATE" ]; then
  echo 0 > "$STATE"
fi

# =========================
# Read state & log size
# =========================
last_line=$(cat "$STATE")
total_lines=$(wc -l < "$LOG")

# =========================
# Count NEW SSH failures
# =========================
new_failures=$(
  sed -n "$((last_line+1)),$total_lines p" "$LOG" |
  grep -E 'sshd.*Failed password' |
  wc -l
)

# =========================
# Update state
# =========================
echo "$total_lines" > "$STATE"

# =========================
# Alert logic
# =========================
if [ "$new_failures" -ge "$THRESHOLD" ]; then
  MESSAGE="⚠️  $new_failures new SSH failed login attempts detected!"

  echo "$(date) ALERT: $new_failures new SSH failures" >> "$ALERTS"
  echo "$MESSAGE"

  notify-send \
    --urgency=critical \
    "Sys-Guard Security Alert" \
    "$MESSAGE"
else
  echo "✅ No suspicious activity"
fi
