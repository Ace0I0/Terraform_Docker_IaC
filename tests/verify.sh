#!/bin/bash

set -euo pipefail

echo "===== CONTAINER VERIFICATION ====="

test "$(docker inspect -f '{{.State.Running}}' agent)" = "true"
test "$(docker inspect -f '{{.State.Running}}' collector)" = "true"

docker ps

echo "Both containers are running."

echo "===== EVENT COLLECTION VERIFICATION ====="

docker exec -i collector python -u - <<'PY'
import json
import time

LOG_FILE = "/data/events.jsonl"

for attempt in range(18):
    try:
        with open(LOG_FILE, "r") as file:
            events = [
                json.loads(line)
                for line in file
                if line.strip()
            ]

        statuses = {event["status"] for event in events}

        if len(events) >= 5 and {"success", "failed"}.issubset(statuses):
            print(f"Collected events: {len(events)}")

            for event in events:
                print(json.dumps(event))

            print("Successful and failed login events verified.")
            break

    except (FileNotFoundError, json.JSONDecodeError):
        pass

    print("Waiting for sufficient login events...")
    time.sleep(5)

else:
    raise SystemExit("FAIL: Insufficient login events.")
PY

echo "===== HTTP COMMUNICATION VERIFICATION ====="

agent_logs=$(docker logs agent 2>&1)

echo "$agent_logs"

if ! grep -q "Collector response: 201" <<< "$agent_logs"; then
    echo "FAIL: No successful collector response found."
    exit 1
fi

echo "HTTP communication verified."

echo "===== STORAGE VERIFICATION ====="

docker volume inspect security-logs

echo "===== ALL TESTS PASSED ====="