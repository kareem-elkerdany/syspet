#!/bin/bash
# Writes a line to data/alerts.log when a value crosses its limit
cd "$(dirname "$0")/.." || exit 1
previous=""
while true; do
  source web/thresholds.conf
  current=$(tail -n 1 data/history.csv)
  if [ -n "$previous" ] && [ "$current" != "$previous" ]; then
    printf '%s\n%s\n' "$previous" "$current" |
      awk -F, -v c="$CPU" -v d="$DISK" -v l="$LOAD" -v z="$ZOMBIES" '
        NR==1 { pc=$2; pd=$4; pl=$5; pz=$7 }
        NR==2 {
          if ($2+0 >= c+0 && pc+0 < c+0) print "CPU high: " $2 "%"
          if ($4+0 >= d+0 && pd+0 < d+0) print "Disk high: " $4 "%"
          if ($5+0 >= l+0 && pl+0 < l+0) print "Load high: " $5
          if ($7+0 >= z+0 && pz+0 < z+0) print "Zombies: " $7
        }' |
      while read -r message; do
        echo "$(date '+%F %T') $message" | tee -a data/alerts.log
      done
  fi
  previous="$current"
  sleep 3
done
