# SysPet
A monitoring tool that shows the computer's health as a pet on a web page.

## Owners
- Senses (collector) and Brain: Kareem
- Face (web) and Guard dog: Eyad

## How to run (current version)
1. Data: `mkdir -p data && echo "time,cpu,mem,disk,load,net,zombies" > data/history.csv`
   then `while true; do ./collector/collect.sh >> data/history.csv; sleep 3; done`
2. Web page: `docker compose up`, then open http://localhost:8080/web/
3. Alerts: `./web/alerts.sh`
