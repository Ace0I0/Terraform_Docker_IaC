terraform {
  required_version = ">= 1.4.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.2"
    }
  }
}
provider "docker" {}

# Docker Network
resource "docker_network" "security_network" {
  name   = "cybersecurity-network"
  driver = "bridge"
}

# Persistent Log Storage
resource "docker_volume" "security_logs" {
  name = "security-logs"
}

# Collector Image
resource "docker_image" "collector" {
  name = "security-collector:local"

  build {
    context    = "${path.module}/collector"
    dockerfile = "Dockerfile"
  }
}

# Agent Image
resource "docker_image" "agent" {
  name = "security-agent:local"

  build {
    context    = "${path.module}/agent"
    dockerfile = "Dockerfile"
  }
}

# Collector Container
resource "docker_container" "collector" {
  name  = "collector"
  image = docker_image.collector.image_id

  networks_advanced {
    name = docker_network.security_network.name
  }

  volumes {
    volume_name    = docker_volume.security_logs.name
    container_path = "/data"
  }

  env = [
    "LOG_FILE=/data/events.jsonl"
  ]
}

# Agent Container
resource "docker_container" "agent" {
  name  = "agent"
  image = docker_image.agent.image_id

  networks_advanced {
    name = docker_network.security_network.name
  }

  env = [
    "COLLECTOR_URL=http://collector:5000/events",
    "EVENT_INTERVAL=5"
  ]

  depends_on = [
    docker_container.collector
  ]
}
