#!/usr/bin/env bash

# SysPet Brain - predicts possible system trouble in the next 30 minutes.

HISTORY="${HISTORY:-data/history.csv}"
OUTPUT="${OUTPUT:-data/brain.txt}"

CPU_LIMIT=70
LOAD_LIMIT=2.0
DISK_LIMIT=90
ZOMBIE_LIMIT=3

if [[ ! -f "$HISTORY" ]]; then
    echo "ERROR: History file not found: $HISTORY"
    exit 1
fi

if [[ $(wc -l < "$HISTORY") -lt 3 ]]; then
    echo "ERROR: Not enough history data."
    exit 1
fi


RESULT=$(awk -F, -v cpu_limit="$CPU_LIMIT" \
    -v load_limit="$LOAD_LIMIT" \
    -v disk_limit="$DISK_LIMIT" \
    -v zombie_limit="$ZOMBIE_LIMIT" '
NR > 1 {
    timestamps[NR]=$1
    cpu[NR]=$2
    load[NR]=$5
    disk[NR]=$4
    zombies[NR]=$7
    count++
}

END {
    if (count < 20) {
        print "ERROR: Need at least 20 measurements."
        exit 1
    }

    start=NR-19
    middle=start+9
    finish=NR

    elapsed=(timestamps[finish]-timestamps[start])/60

    if (elapsed <= 0) {
        print "ERROR: Invalid timestamps."
        exit 1
    }

    for (i=start; i<=middle; i++) {
        cpu_first+=cpu[i]
        load_first+=load[i]
        disk_first+=disk[i]
        zombie_first+=zombies[i]
    }

    for (i=middle+1; i<=finish; i++) {
        cpu_last+=cpu[i]
        load_last+=load[i]
        disk_last+=disk[i]
        zombie_last+=zombies[i]
    }

    cpu_first/=10
    cpu_last/=10
    load_first/=10
    load_last/=10
    disk_first/=10
    disk_last/=10
    zombie_first/=10
    zombie_last/=10

    cpu_forecast=cpu_last+(cpu_last-cpu_first)*30/elapsed
    load_forecast=load_last+(load_last-load_first)*30/elapsed
    disk_forecast=disk_last+(disk_last-disk_first)*30/elapsed
    zombie_forecast=zombie_last+(zombie_last-zombie_first)*30/elapsed
    if (cpu_forecast < 0) cpu_forecast=0
    if (cpu_forecast > 100) cpu_forecast=100
    if (load_forecast < 0) load_forecast=0
    if (disk_forecast < 0) disk_forecast=0
    if (disk_forecast > 100) disk_forecast=100
    if (zombie_forecast < 0) zombie_forecast=0


    worried=0
    reason=""

    if (cpu_last >= cpu_limit || cpu_forecast >= cpu_limit) {
        worried=1
        reason="CPU usage is increasing and may reach its warning threshold."
    }

    if (load_last >= load_limit || load_forecast >= load_limit) {
        worried=1
        reason=reason " System load may also become high."
    }

    if (disk_last >= disk_limit || disk_forecast >= disk_limit) {
        worried=1
        reason=reason " Disk usage may reach its warning threshold."
    }

    if (zombie_last >= zombie_limit || zombie_forecast >= zombie_limit) {
        worried=1
        reason=reason " Zombie processes may reach the warning threshold."
    }

    if (!worried)
        reason="No warning threshold is predicted to be reached."

    if (worried)
        mood="worried"
    else
        mood="happy"

    printf "Prediction: %s\n", mood
    printf "Prediction horizon: 30 minutes\n"
    printf "CPU forecast: %.1f%%\n", cpu_forecast
    printf "Load forecast: %.2f\n", load_forecast
    printf "Disk forecast: %.1f%%\n", disk_forecast
    printf "Zombie forecast: %.2f\n", zombie_forecast
    printf "Reason: %s\n", reason
}' "$HISTORY"
)


mkdir -p "$(dirname "$OUTPUT")"

{
    printf '%s\n' "$RESULT" | awk -F': ' '/^Prediction:/ {print tolower($2)}'
    echo "===== SysPet Brain Report ====="
    echo "Generated: $(date)"
    echo ""
    printf '%s\n' "$RESULT"
} > "$OUTPUT"

cat "$OUTPUT"

