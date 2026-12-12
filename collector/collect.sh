#!/bin/bash
# collect.sh - prints ONE line of metrics: time,cpu,mem,disk,load,net,zombies

# Where to read /proc from. On the VM it is /proc.
# Later, inside Docker, we will set PROC_DIR=/host/proc so the container reads the VM's metrics.
PROC="${PROC_DIR:-/proc}"

# Which path to measure disk usage on. Later in Docker we will point it at the VM's disk.
DISK_PATH="${DISK_PATH:-/}"

# CPU usage in percent
get_cpu() {
  # read the first line of /proc/stat: the CPU time counters since boot
  read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < "$PROC/stat"
  sleep 1
  # read the same counters again after 1 second
  read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < "$PROC/stat"
  idle1=$((i1 + w1))
  idle2=$((i2 + w2))
  total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
  total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))
  dt=$((total2 - total1))   # total time that passed
  di=$((idle2 - idle1))     # idle time that passed
  if [ "$dt" -le 0 ]; then
    echo 0
  else
    echo $(( 100 * (dt - di) / dt ))   # busy time as a percentage
  fi
}

# Memory usage in percent: (total - available) / total
get_mem() {
  awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2}
       END {printf "%d", (t - a) * 100 / t}' "$PROC/meminfo"
}

# Zombie processes: count the processes whose State line says "(zombie)"
get_zombies() {
  grep -h '^State:' "$PROC"/[0-9]*/status 2>/dev/null | grep -c '(zombie)'
}

# Disk usage in percent for DISK_PATH
get_disk() {
  df -P "$DISK_PATH" | awk 'NR==2 {gsub("%", "", $5); print $5}'
}

# Load average over the last 1 minute
get_load() {
  cut -d' ' -f1 "$PROC/loadavg"
}

# Number of active network connections (TCP and UDP, not listening)
get_net() {
  ss -tun | tail -n +2 | wc -l
}

# Put it all together as one CSV line
printf "%s,%s,%s,%s,%s,%s,%s\n" \
  "$(date +%s)" "$(get_cpu)" "$(get_mem)" "$(get_disk)" \
  "$(get_load)" "$(get_net)" "$(get_zombies)"
