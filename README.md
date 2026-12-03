# Cybersecurity Log Collection with Terraform and Docker

## Project Overview

**Selected Option:** Option 3: Cybersecurity Log Collection

This project demonstrates the use of Infrastructure as Code (IaC) through Terraform to deploy a small cybersecurity log collection environment. A Python agent generates simulated successful and failed login events and sends them as JSON to a Flask collector.

Both containers communicate through a custom Docker bridge network using the collector's container name. Collected events are stored in a Docker named volume as `events.jsonl`, demonstrating centralized security monitoring and persistent log storage.

## Infrastructure

| Resource | Name |
|---|---|
| Python Agent Container | `agent` |
| Flask Collector Container | `collector` |
| Agent Image | `security-agent:local` |
| Collector Image | `security-collector:local` |
| Docker Network | `cybersecurity-network` |
| Named Volume | `security-logs` |

## Prerequisites

Terraform and Docker must be installed, and Docker Engine must be running.

```bash
terraform version
docker version
docker ps
```

## Deployment

Initialize, format, validate, and deploy the Terraform infrastructure:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Verification

Verify that both containers are running and connected to the custom network:

```bash
docker ps
docker network inspect cybersecurity-network
```

Verify successful HTTP communication, named volume creation, and stored cybersecurity events:

```bash
docker logs --tail 20 agent
docker volume inspect security-logs
docker exec collector tail -n 10 /data/events.jsonl
```

The agent sends events every five seconds to `http://collector:5000/events`. Successful HTTP 201 responses indicate that the collector has accepted and stored the events.

Verify that at least five events have been stored, including successful and failed login attempts.

Run a second Terraform plan to verify that the infrastructure matches the configuration:

```bash
terraform plan
```

Expected output:

```text
No changes. Your infrastructure matches the configuration.
```

## Cleanup

After collecting verification evidence, destroy the infrastructure:

```bash
terraform destroy
```

This removes all six Terraform-managed resources, including the named volume and its stored events.