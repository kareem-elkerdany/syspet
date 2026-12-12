#!/usr/bin/env bash

cd "$(dirname "$0")/.." || exit 1

while true; do
    ./brain/predict.sh >/dev/null
    sleep 10
done
