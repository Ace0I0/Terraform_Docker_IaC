import os
import time
import uuid
import random
import requests
from datetime import datetime, timezone

COLLECTOR_URL = os.getenv(
    "COLLECTOR_URL",
    "http://collector:5000/events"
)

EVENT_INTERVAL = int(os.getenv("EVENT_INTERVAL", "5"))

USERNAMES = ["admin", "employee", "guest", "root"]


def generate_event():
    return {
        "event_id": str(uuid.uuid4()),
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "event_type": "login",
        "username": random.choice(USERNAMES),
        "source_ip": f"192.0.2.{random.randint(1, 254)}",
        "status": random.choice(["success", "failed"])
    }


def send_event(event):
    try:
        response = requests.post(
            COLLECTOR_URL,
            json=event,
            timeout=5
        )

        response.raise_for_status()

        print(f"Event sent: {event['event_id']}")
        print(f"Login status: {event['status']}")
        print(f"Collector response: {response.status_code}")

    except requests.exceptions.RequestException as error:
        print(f"Failed to send event: {error}")


if __name__ == "__main__":
    print("Security monitoring agent started")
    print(f"Collector URL: {COLLECTOR_URL}")

    while True:
        event = generate_event()
        send_event(event)
        time.sleep(EVENT_INTERVAL)