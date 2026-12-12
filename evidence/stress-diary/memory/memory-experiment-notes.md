# SysPet Memory Stress Experiment — Kareem

## Objective
Demonstrate that SysPet detects increased memory usage and records the change in collector history.

## Environment
- Environment: WSL2 Ubuntu
- Total RAM: 3.8 GiB
- Collector: collector/run.sh
- Sampling interval: 3 seconds
- History file: ~/syspet/data/history.csv

## Procedure and observations
1. Recorded baseline memory usage of approximately 13%.
2. Allocated and actively touched 512 MiB using Python.
3. Held the allocation for 120 seconds.
4. Memory usage increased to 27%.
5. The collector recorded the increased memory usage in history.csv.
6. Released the allocation.
7. Memory usage returned to approximately 14%, with 3.3 GiB available RAM.

## Mood observation
The pet remained SLEEPING during the experiment.
This is expected because the current web mood logic does not use memory usage as a mood trigger. Memory is collected and displayed, but does not currently change the pet's mood.

## Evidence images
- memory-2-stress.png: Memory usage increased to 27%.
- memory-3-recovery.png: Memory usage returned to 14%.

## Conclusion
The collector successfully detected and recorded increased memory usage and its recovery after the test.
