# Using GKE Autopilot to reduce management costs for a startup
# Autopilot offloads node operations and scales effortlessly based on pod requirements.

provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. Provide an isolated VPC Network
resource "google_compute_network" "vpc" {
  name                    = "${var.project_id}-vpc"
  auto_create_subnetworks = false
}

# 2. Add a private Subnet for the GKE cluster
resource "google_compute_subnetwork" "subnet" {
  name          = "${var.project_id}-subnet"
  region        = var.region
  network       = google_compute_network.vpc.name
  ip_cidr_range = "10.0.0.0/16"
}

# 3. Provision GKE Autopilot Cluster
# We utilize Autopilot because it aligns closely with Cost-Efficiency out-of-the-box.
resource "google_container_cluster" "primary" {
  name     = "${var.project_id}-gke-cluster"
  location = var.region

  # Enable Autopilot for hands-off management and granular billing (per pod)
  enable_autopilot = true

  network    = google_compute_network.vpc.name
  subnetwork = google_compute_subnetwork.subnet.name

  # Tie cluster release to Google's regular patching cadence
  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {
    cluster_ipv4_cidr_block  = "/16"
    services_ipv4_cidr_block = "/22"
  }
}
