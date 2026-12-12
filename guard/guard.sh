#!/bin/bash
# Guard dog: warns about security events
cd "$(dirname "$0")/.." || exit 1
mkdir -p data

# all TCP ports that are waiting for connections
list_ports() { ss -tlnH | awk '{print $4}' | sort -u; }

list_ports > data/ports.known      # what is normal at the start

while true; do
  sleep "${INTERVAL:-10}"
  list_ports > data/ports.now
  comm -13 data/ports.known data/ports.now | while read -r port; do
    echo "$(date '+%F %T') SECURITY new listening port: $port" | tee -a data/alerts.log
  done
  cp data/ports.now data/ports.known
done
