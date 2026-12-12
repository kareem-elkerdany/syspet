o
## Eyad 1: web page
- Options: Claude's first page, or a page with a color for each mood.
- Choice: the colored page, with alerts and a report link added.
- Why: 

## Eyad 2: web server
- Options: python3 -m http.server, or nginx in Docker.
- Choice: nginx in Docker (unprivileged and read-only).
- Why: 

## Eyad 3: where the limits are kept
- Options: inside the code, or in web/thresholds.conf.
- Choice: web/thresholds.conf for the page and alerts.
- Why: 

## Eyad 4: guard dog checks
- Options: failed logins, new ports, high-CPU processes, changed files.
- Choice: new ports and changed files.
- Why: 
