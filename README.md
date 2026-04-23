# CloudEagle Sync Service Infrastructure

Welcome to the CloudEagle Sync Service infrastructure repository. 

This repository contains the CI/CD pipeline, architectural designs, Kubernetes manifests, and IaC (Terraform) needed to successfully deploy a scalable and cost-effective iteration of the Sync-Service.

## Core Values Addressed
1. **Cost-Optimization (Startup Context)**: Central to the design is the choice of **GKE Autopilot** and managed services (MongoDB Atlas, Cloud Logging) which radically reduce operational payload. You pay only for running pods, mitigating idle node waste, and avoid hiring dedicated headcount to manage bare-metal infrastructure.
2. **Site Reliability**: Implementing **Trunk-Based Development** paired with a CI/CD pipeline that enforces rigorous testing. Deployment uses Kubernetes **Rolling Updates** alongside Liveness/Readiness probes ensuring **Zero-Downtime**. 
3. **Security**: We eliminate the use of raw, long-lived credentials. By combining **Workload Identity** with **GCP Secret Manager**, the Spring Boot application fetches MongoDB credentials completely securely at runtime. 

## Repository Structure
* `/architecture.md` - Technical outline of the infrastructure and compute tiering.
* `/design.md` - CI/CD pipeline strategy, Branching handling, and Deployment models.
* `/cicd/Jenkinsfile` - Declarative pipeline ensuring safe deployment to Production. 
* `/terraform/` - Modular code to bootstrap the VPC and Kubernetes environment.
* `/k8s/` - Contains the Deployment and Service manifests required by Kubernetes.

Together, these artifacts provide a clear, modern roadmap for migrating from static compute VMs into a scalable, high-velocity cloud-native environment.
