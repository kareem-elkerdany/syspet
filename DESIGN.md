# SysPet Design

## Brain Component

### Purpose
The Brain predicts possible system health problems during the next 30 minutes using previously collected system metrics.

### Implementation
The Brain is implemented using Bash and AWK.

Main script:
- `brain/predict.sh`

Input:
- `data/history.csv`

Output:
- `data/brain.txt`

### Metrics Analyzed
The Brain analyzes:
- CPU usage
- System load
- Disk usage
- Zombie processes

### Prediction Algorithm
1. Read the system history CSV file.
2. Check that at least 20 measurements are available.
3. Divide the latest 20 measurements into two groups of 10.
4. Calculate the average of each group.
5. Compare the averages to determine the trend.
6. Extrapolate the trend over the next 30 minutes.
7. Compare the forecast and latest averages against warning thresholds.

### Warning Thresholds
- CPU: 70%
- Load: 2.0
- Disk: 90%
- Zombie processes: 3

### Pet Mood
The Brain produces two possible predictions:
- Happy: No warning threshold is predicted to be reached.
- Worried: At least one warning threshold is reached or predicted to be reached.

### Face Integration
The Brain writes its predicted mood as the first line of `data/brain.txt`.

The Face reads this file and uses the prediction to determine whether the pet should display the Worried mood.

### Limitations
The prediction is based on recent historical trends. It is an estimate, not a guarantee of future system behavior.

## Thresholds from Eyad's stress diary
- CPU 70%: normal use is low, and the CPU test reached 100%.
- Load 2.0: normal load was under 1, and the test reached 6.10. The VM has 2 cores.
- Disk 90%: normal use was 49%, and above 90% little free space is left.
- Memory reached 91% in the test. We show memory but have no memory mood.
- Zombies 3: chosen without a test.
