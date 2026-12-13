
## Eyad 1: two pages shown at once
- Error: the old page appeared under the new page.
- What I thought: 
- What it really was: the old HTML was not fully deleted in nano.
- Fix: sed -i '/<\/html>/q' web/index.html

## Eyad 2: the site can't be reached
- Error: localhost:8080 did not open. Later: "Command 'docker' not found".
- What I thought: 
- What it really was: Docker was not installed on the VM.
- Fix: installed docker.io and docker-compose-v2, then rebooted.

## Eyad 3: Docker build failed
- Error: "/brain": not found
- What I thought: 
- What it really was: I merged without git fetch, so the brain folder was not on my computer.
- Fix: git fetch origin, then git merge origin/main.
