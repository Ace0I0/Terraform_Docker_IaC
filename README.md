# Cybersecurity Log Collection | CI/CD Pipeline

## Project Overview

This project integrates GitHub Actions, Terraform, and Docker into an automated CI/CD pipeline for a cybersecurity log collection system.

A Python agent generates simulated successful and failed login events and sends them to a Flask collector through a custom Docker network. The collector stores incoming events in a Docker named volume as `events.jsonl`.

## Infrastructure

| Resource | Name |
|---|---|
| Agent Container | `agent` |
| Collector Container | `collector` |
| Agent Image | `security-agent:local` |
| Collector Image | `security-collector:local` |
| Docker Network | `cybersecurity-network` |
| Named Volume | `security-logs` |

## CI/CD Pipeline

The GitHub Actions workflow is located in `.github/workflows/ci-cd.yml` and automatically executes whenever changes are pushed to the `main` branch.

The workflow uses a GitHub-hosted Ubuntu runner to deploy and test the infrastructure within its local Docker environment.

The pipeline performs the following steps:

1. Checks out the repository and sets up Terraform.
2. Initializes, checks formatting, and validates the Terraform configuration.
3. Generates a Terraform execution plan.
4. Builds Docker images and deploys the infrastructure through Terraform.
5. Verifies the deployed infrastructure and application functionality.
6. Destroys the infrastructure after testing.

Workflow results can be viewed under the repository's **Actions** tab.

## Automated Testing

The `tests/verify.sh` script verifies:

- Both Docker containers are running.
- At least five JSON login events are collected.
- Both successful and failed login events are present.
- HTTP communication returns a successful `201` response.
- The named volume exists.

The workflow fails if the verification script detects an unsuccessful test.

## Manual Deployment

Terraform and Docker must be installed, and Docker Engine must be running.

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Manual Verification

```bash
docker ps
docker network inspect cybersecurity-network
bash tests/verify.sh
```

## Cleanup

```bash
terraform destroy
```

This removes all Terraform-managed resources, including the named volume and its stored events. Cleanup is also performed automatically by the GitHub Actions workflow.