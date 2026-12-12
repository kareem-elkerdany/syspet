# SysPet Disk Stress Experiment — Kareem

## Objective
Demonstrate that SysPet detects increased disk usage, changes to HUNGRY, and returns to a normal mood after the test file is removed.

## Environment and setup
- Environment: WSL2 Ubuntu
- Measured filesystem: `/tmp` (RAM-backed tmpfs; 2.0 GB total)
- Collector: `collector/run.sh`
- History file: `~/syspet/data/history.csv`
- Sampling interval: 3 seconds
- Normal web threshold: `DISK=90`
- Temporary experiment-only web threshold: `DISK=40` (restored to 90 after the test)

## Procedure and observations
1. Started the collector with `DISK_PATH=/tmp`, writing to `~/syspet/data/history.csv`.
2. Baseline `/tmp` usage was 0%; history showed disk usage 0–1%.
3. Created the test file with `fallocate -l 1G /tmp/syspet-disk-test.tmp`.
4. `/tmp` usage rose to 53%. The collector recorded disk=53 repeatedly, and the web page displayed HUNGRY.
5. Removed the test file with `rm /tmp/syspet-disk-test.tmp`.
6. `/tmp` usage returned to 1%. The collector recorded disk=1 and the pet changed to SLEEPING after the idle period.
7. Restored `~/syspet/web/thresholds.conf` to `DISK=90` and stopped collector PID 9464.

## Evidence images
- `disk-1-hungry-mood.webp`: Web page shows HUNGRY and 53% disk usage.
- `disk-2-hungry-history.webp`: Terminal shows 53% tmpfs usage and matching collector history rows; web page remains HUNGRY.
- `disk-3-recovery.webp`: Terminal shows `/tmp` back to 1% and recovery history; web page shows SLEEPING.

## Important limitation
The experiment measured `/tmp`, which is RAM-backed (`tmpfs`), not the persistent root disk. The 1 GB file therefore consumed memory-backed temporary storage. The web threshold was temporarily lowered from 90% to 40% only to demonstrate the HUNGRY transition with this 2 GB test filesystem; the original 90% setting was restored afterward. Do not describe this as filling the main disk.
