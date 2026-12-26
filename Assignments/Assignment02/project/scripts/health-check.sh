#!/usr/bin/env bash
# Usage: ./health-check.sh WEB1_IP WEB2_IP WEB3_IP
set -u

LOG_FILE="$HOME/backend-health.log"
INTERVAL=30

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 WEB1_IP WEB2_IP WEB3_IP"
  exit 1
fi

names=(web-1 web-2 web-3)
ips=("$@")
state=(up up up)

log() {
  printf '%s %s\n' "$(date -u '+%F %T UTC')" "$*" | tee -a "$LOG_FILE"
}

while true; do
  for i in 0 1 2; do
    if curl -fsS --max-time 5 -o /dev/null "http://${ips[$i]}/"; then
      if [[ ${state[$i]} == down ]]; then
        log "RECOVERED ${names[$i]} (${ips[$i]})"
      else
        log "OK ${names[$i]} (${ips[$i]})"
      fi
      state[$i]=up
    else
      log "ALERT ${names[$i]} (${ips[$i]}) is DOWN"
      logger -t backend-health "${names[$i]} is DOWN"
      state[$i]=down
    fi
  done
  sleep "$INTERVAL"
done