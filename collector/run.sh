#!/bin/bash
# run.sh - runs collect.sh again and again and saves each line in the history file

INTERVAL="${INTERVAL:-5}"             # seconds to wait between measurements (default 5)
DIR="$(cd "$(dirname "$0")" && pwd)"  # the folder where this script lives
HISTORY="${HISTORY:-$DIR/../data/history.csv}"  # history file: data/history.csv in the repo (default)

HEADER="time,cpu,mem,disk,load,net,zombies"

# Make sure the data folder exists
mkdir -p "$(dirname "$HISTORY")"

# If the file is missing or empty, write the header line first
if [ ! -s "$HISTORY" ]; then
  echo "$HEADER" > "$HISTORY"
fi

# Repeat forever: measure, append one line, wait
while true; do
  "$DIR/collect.sh" >> "$HISTORY"
  sleep "$INTERVAL"
done
