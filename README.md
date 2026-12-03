# (Option 3) Cybersecurity Log Collection with Terraform and Docker

## Project Overview

This project demonstrates the use of Infrastructure as Code (IaC) through Terraform to deploy and manage a containerized cybersecurity log collection environment. The infrastructure consists of two Docker containers connected through a custom Docker bridge network.

A Python agent generates simulated successful and failed login events, which are transmitted to a Flask collector through HTTP POST requests. The collector validates incoming events and stores them in a JSONL file within a persistent Docker named volume.

## Technologies Used

- Terraform
- Docker
- Python
- Flask
- Requests
- Git and GitHub
- WSL2

## Infrastructure Architecture

The entire Docker infrastructure is provisioned and managed through Terraform.

| Resource | Name | Purpose |
|---|---|---|
| Docker Container | agent | Generates and transmits simulated login events |
| Docker Container | collector | Receives, validates, and stores incoming events |
| Docker Image | security-agent:local | Contains the Python agent and its dependencies |
| Docker Image | security-collector:local | Contains the Flask collector and its dependencies |
| Docker Network | cybersecurity-network | Enables communication between the two containers |
| Docker Volume | security-logs | Provides persistent storage for collected events |

Both containers communicate through a custom Docker bridge network. Docker's internal DNS allows the agent to communicate with the collector using its container name rather than a hardcoded IP address.

The collector does not require an externally published port since communication occurs within the Docker network.

## Project Structure

```text
Terraform_Docker_IaC/
├── agent/
│   ├── Dockerfile
│   ├── agent.py
│   └── requirements.txt
├── collector/
│   ├── Dockerfile
│   ├── collector.py
│   └── requirements.txt
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
└── README.md
```

## Application Functionality

### Python Agent

The Python agent generates synthetic login events at five-second intervals. Each event contains a unique event ID, UTC timestamp, event type, username, simulated source IP address, and login status.

The generated events are transmitted as JSON payloads to the following endpoint:

```text
http://collector:5000/events
```

The agent also implements basic exception handling to prevent failed HTTP requests from terminating the application.

### Flask Collector

The Flask collector listens for incoming HTTP POST requests through the `/events` endpoint on port 5000.

Incoming events are validated to ensure that all required fields are present and that the login status is valid. Successfully validated events are appended to the following file:

```text
/data/events.jsonl
```

The collector returns an HTTP 201 response when an event is successfully stored and an HTTP 400 response when an event fails validation.

### Example Security Event

```json
{
    "event_id": "550e8400-e29b-41d4-a716-446655440000",
    "timestamp": "2026-12-02T20:30:00+00:00",
    "event_type": "login",
    "username": "admin",
    "source_ip": "192.0.2.15",
    "status": "failed"
}
```

### Persistent Storage

Collected events are stored within a Docker named volume called `security-logs`, which is mounted to the `/data` directory inside the collector container.

This allows collected events to remain available independently of the collector container's lifecycle, provided the named volume is not removed.

## Environment Setup

Before deploying the infrastructure, ensure that Terraform and Docker are installed and that Docker Engine is running.

Verify the environment using the following commands:

```bash
terraform version
docker version
docker ps
```

## Infrastructure Deployment

Initialize Terraform and download the required Docker provider:

```bash
terraform init
```

Format and validate the Terraform configuration:

```bash
terraform fmt
terraform validate
```

Generate an execution plan to review the infrastructure that will be created:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

Terraform builds both Docker images and provisions the two containers, custom network, and named volume.

## Infrastructure Verification

### Container Verification

Verify that both containers are running:

```bash
docker ps
```

Inspect the resources currently managed by Terraform:

```bash
terraform state list
```

### Network Verification

Inspect the custom Docker network and verify that both containers are connected:

```bash
docker network inspect cybersecurity-network
```

Verify that the agent can resolve the collector using its container name:

```bash
docker exec agent python -c "import socket; print(socket.gethostbyname('collector'))"
```

### Application Communication

Inspect the agent and collector logs:

```bash
docker logs --tail 20 agent
docker logs --tail 20 collector
```

Successful HTTP 201 responses indicate that the agent is communicating with the collector and that events are being accepted and stored.

### Storage Verification

Inspect the Docker named volume:

```bash
docker volume inspect security-logs
```

View the five most recent collected events:

```bash
docker exec collector tail -n 5 /data/events.jsonl
```

Verify the total number of collected events:

```bash
docker exec collector wc -l /data/events.jsonl
```

At least five synthetic events should be collected, including examples of both successful and failed login attempts.

### Terraform Lifecycle Verification

After deployment, execute a second Terraform plan:

```bash
terraform plan
```

The expected result is:

```text
No changes. Your infrastructure matches the configuration.
```

This demonstrates that the deployed infrastructure matches the configuration defined in Terraform and that no additional infrastructure changes are required.

## Infrastructure Cleanup

Before destroying the infrastructure, collected events can optionally be exported for documentation or evidence:

```bash
docker cp collector:/data/events.jsonl ./events.jsonl
```

Remove all infrastructure managed by Terraform:

```bash
terraform destroy
```

This removes the containers, custom network, managed images, and named volume.

**Note:** Destroying the named volume also deletes the security events stored within it.

## Version Control

Application source code, Dockerfiles, Terraform configurations, and the Terraform provider lock file are maintained through Git and GitHub.

Terraform state files, downloaded providers, Python virtual environments, and generated security logs are excluded from version control through the `.gitignore` file.

## Industry Application

Centralized log collection is an important component of cybersecurity monitoring and Security Information and Event Management (SIEM) systems.

While this project uses simulated authentication events, it demonstrates fundamental concepts used in larger security monitoring environments, including:

- Centralized security event collection.
- Structured JSON logging.
- Container-to-container communication.
- Persistent security event storage.
- Automated and repeatable infrastructure provisioning.

The infrastructure can also serve as a foundation for future CI/CD integration through GitHub Actions.