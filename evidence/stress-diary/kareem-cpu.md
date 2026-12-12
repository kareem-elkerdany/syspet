# Stress experiment 1: CPU (Kareem)

Machine: WSL2 Ubuntu (limited to 4 CPUs, 4 GB), prompt kareem@KERDANY
Date: 12/12/2026
Collector: one line about every 6 s in data/history.csv; the web page reads it every 3 s.

## Commands
START=$(date +%s); sleep 30                                                  # baseline
for i in $(seq $(nproc)); do nice -n 19 timeout 90 yes > /dev/null & done   # 4 busy jobs
wait                                                                         # until timeout ends them
sleep 40                                                                     # recovery
awk -F, -v s=$START -v e=$END 'NR==1 || ($1>=s && $1<=e)' ~/syspet/data/history.csv > kareem-cpu.csv

## Times
- Baseline start: 19:03:30
- Stress start:   19:04:00 (4 jobs, 90 s)
- Stress end:     19:05:30
- Recovery end:   about 19:06:10

## What happened (all numbers are from kareem-cpu.csv)
- Baseline (5 rows, 19:03:31 to 19:03:55): CPU 0 %, memory 14 %, disk 1 %, load 0.00. Pet sleeping or happy.
- 19:04:01, first stress row: CPU 99 %, load only 0.32. The pet was already TIRED (kareem-cpu-1-stress-start.png).
- 15 rows in a row with CPU 99 % (19:04:01 to 19:05:26). The load rose slowly from 0.32 to 3.11.
- 19:04:44: load 2.11, pet still TIRED (kareem-cpu-2-tired-load-high.png).
- 19:05:32, after the stress: CPU fell to 1 % at once, but the load fell slowly (2.86, 2.63, 2.42, 2.23). The pet stayed tired a little longer because of the LOAD rule.
- 19:05:56: CPU 0 %, load 1.89 (below LOAD=2.0): pet HAPPY again (kareem-cpu-3-recovery-happy.png).
- 19:06:08: CPU 8 %, load 1.59, pet HAPPY; script output with "28 lines" in kareem-cpu-4-final-output.png.
- Memory stayed at 14 % (15 % in the last row), disk 1 %, zombies 0, network almost 0.
- History lines: kareem-cpu.csv (27 rows + header).

## Why the CPU rule reacts first
CPU usage shows the stress at once. The load average is a smoothed value over the last minute, so it rises and falls slowly. So the CPU rule makes the pet tired first, and the load rule agrees later and also keeps the pet tired for a short time after the stress ends.

## Conclusion for the thresholds
Idle CPU is 0 to 8 %, stress is 99 %, so CPU=70 separates the two clearly.
Idle load is 0.00 to 0.3 and the stress pushed it to 3.11 on 4 CPUs, so LOAD=2.0 fits this machine.
