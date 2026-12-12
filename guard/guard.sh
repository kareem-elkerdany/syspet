#!/bin/bash
# Guard dog: warns about security events
cd "$(dirname "$0")/.." || exit 1
mkdir -p data

alert() { echo "$(date '+%F %T') SECURITY $1" | tee -a data/alerts.log; }

# check 1: listening ports
list_ports() { ss -tlnH | awk '{print $4}' | sort -u; }
list_ports > data/ports.known

# check 2: changed files (canary.txt is our test file)
[ -f data/canary.txt ] || echo "do not touch" > data/canary.txt
WATCH="/etc/passwd /etc/hosts data/canary.txt"
sha256sum $WATCH > data/files.sha

while true; do
  sleep "${INTERVAL:-10}"

  list_ports > data/ports.now
  comm -13 data/ports.known data/ports.now | while read -r port; do
    alert "new listening port: $port"
  done
  cp data/ports.now data/ports.known

  changed=$(sha256sum -c --quiet data/files.sha 2>/dev/null)
  if [ -n "$changed" ]; then
    echo "$changed" | while IFS=: read -r file _; do
      alert "file changed: $file"
    done
    sha256sum $WATCH > data/files.sha
  fi
done




