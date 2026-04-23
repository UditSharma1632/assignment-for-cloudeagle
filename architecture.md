# CloudEagle Infrastructure Architecture

## Infrastructure Overview
This document outlines the proposed GCP infrastructure for the `sync-service` application. The architecture is designed under the constraints of a startup, aggressively prioritizing **cost-efficiency, maintainability, and security** without sacrificing the ability to auto-scale.

### Architecture Diagram
```mermaid
graph TD
    subgraph "External/Internet"
        Client[Users/Clients]
    end

    subgraph "Google Cloud Platform (GCP)"
        subgraph "VPC Network"
            subgraph "Public Subnet / Edge"
                Ingress[GCLB / Nginx Ingress]
            end
            
            subgraph "Private Subnet - GKE Cluster (Autopilot)"
                Pods[Spring Boot Sync-Service Pods]
            end
        end
        
        Secrets[GCP Secret Manager]
        Artifacts[Artifact Registry]
        Logging[Cloud Logging / Monitoring]
    end
    
    subgraph "MongoDB Atlas"
        DB[(MongoDB Cluster)]
    end

    Client -->|HTTPS| Ingress
    Ingress -->|Route Traffic| Pods
    Pods -->|Read/Write| DB
    Pods -.->|Fetch Secrets| Secrets
    Pods -.->|Send Logs| Logging
```

## Key Architectural Choices

### 1. Compute Choice: GKE Autopilot
* **Decision:** We use **Google Kubernetes Engine (GKE) Autopilot**, rather than Compute Engine (VMs) or Cloud Run.
* **Justification:**
  * **vs Compute Engine:** VMs require manual provisioning, OS patching, and complex auto-scaling groups. GKE abstracts the underlying node management away.
  * **vs Cloud Run:** While Cloud Run is excellent for stateless workloads, Spring Boot applications generally have higher startup times (unless compiled with GraalVM) and often maintain persistent connection pools (like MongoDB). GKE keeps the applications warm and readily handles auto-scaling horizontally based on CPU/RAM usage.
  * **Autopilot Advantage:** Autopilot dramatically lowers Day-2 operational overhead for a startup. We only pay for the Pods' requested compute, rather than paying for idle nodes.

### 2. Database Choice: MongoDB Atlas
* **Decision:** **MongoDB Atlas** hosted on GCP, utilizing VPC Peering or Private Service Connect.
* **Justification:** Hosting MongoDB natively on VMs or deploying it inside the GKE cluster introduces massive data management, backup, and replication overheads. By using Atlas on GCP, we offload DBA responsibilities and maintain highly available managed clusters, conforming to Site Reliability requirements.

### 3. Networking Basics
* **VPC Layer:** The cluster operates inside a privately configured VPC subnet to prevent direct internet exposure.
* **Ingress:** We use an Ingress Controller (like GKE Ingress / Google Cloud Load Balancer) to expose just the necessary HTTP/HTTPS routes securely to the public, backed by GCP Managed SSL certificates.
* **Egress:** Traffic flows through a Cloud NAT to allow pods to communicate with external services (like accessing OS packages or third-party APIs) securely without having external IPs themselves.

### 4. Secrets & IAM
* **GCP Secret Manager:** Integrated to cleanly separate sensitive config from code. 
* **Workload Identity:** GKE is configured with Workload Identity. Pods can natively authenticate to GCP services (like Secret Manager or Artifact Registry) via an IAM service account bound to a Kubernetes Service Account. We avoid static JSON keys altogether, maximizing security posture.

### 5. Logging & Monitoring
* **Stack:** **Google Cloud Operations (formerly Stackdriver)**.
* **Justification:** As GKE Autopilot natively integrates with Cloud Logging and Cloud Monitoring out-of-the-box, we avoid deploying third-party agents like Prometheus/Grafana or ELK stacks, further saving computational and administrative costs. Metrics such as JVM memory footprints can be exported out easily to Cloud Monitoring.
