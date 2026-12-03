import os
import json
from flask import Flask, request, jsonify

app = Flask(__name__)

LOG_FILE = os.getenv("LOG_FILE", "/data/events.jsonl")

REQUIRED_FIELDS = {
    "event_id",
    "timestamp",
    "event_type",
    "username",
    "source_ip",
    "status"
}


@app.route("/events", methods=["POST"])
def receive_event():
    event = request.get_json(silent=True)

    # Validate the incoming event
    if not isinstance(event, dict):
        return jsonify({"error": "Invalid JSON"}), 400

    if not REQUIRED_FIELDS.issubset(event):
        return jsonify({"error": "Missing required fields"}), 400

    if event["status"] not in ("success", "failed"):
        return jsonify({"error": "Invalid login status"}), 400

    # Append the event to persistent storage
    with open(LOG_FILE, "a", encoding="utf-8") as file:
        file.write(json.dumps(event) + "\n")

    print(f"Event collected: {event['event_id']}")

    return jsonify({"message": "Event collected"}), 201


if __name__ == "__main__":
    os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)

    app.run(host="0.0.0.0", port=5000)