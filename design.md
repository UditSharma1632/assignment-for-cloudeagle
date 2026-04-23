# CloudEagle Sync Service - CI/CD & Deployment Design

## 1. Branching Strategy
We use **Trunk-Based Development** to streamline integration and delivery.
* **Branches to Environments Mapping:**
  * `main` (or `master`): The single source of truth. All feature branches merge here via Pull Requests.
  * **QA Environment:** Deployed automatically upon every successful PR merge to `main`.
  * **Staging Environment:** Deployed automatically or via a scheduled cut from `main`. Staging acts as an exact replica of production.
  * **Production Environment:** Requires a **Manual Approval Step** within the Jenkins pipeline before deploying the artifact from Staging to Production.
* **Avoiding Accidental Prod Deployments:** The Jenkins pipeline includes an explicit `input` step for the Production stage. Only authorized personnel (e.g., Lead Engineer/DevOps) can click "Approve" to unblock the deployment. Additionally, branch protection rules prevent direct pushes to `main`.

## 2. Jenkins Pipeline
* **High-Level Stages:**
  1. **Checkout & Lint:** Clone the repo, run code quality tools.
  2. **Test:** Execute Unit Tests and Integration Tests.
  3. **Build & Package:** Build the Spring Boot executable, then build the Docker container image.
  4. **Security Scan:** Scan the Docker container for vulnerabilities (e.g., using Trivy).
  5. **Push:** Push the tagged image to GCP Artifact Registry.
  6. **Deploy to QA:** Apply Kubernetes manifests to the QA namespace/cluster.
  7. **Deploy to Staging:** Apply manifests to the Staging namespace/cluster.
  8. **Approval (Prod):** Wait for human intervention to proceed.
  9. **Deploy to Prod:** Apply manifests to the Production namespace/cluster.
* **PR vs Merge:** 
  * On a Pull Request: Only `Lint`, `Test`, and `Build` stages run. No container is pushed or deployed.
  * On a Merge: The entire pipeline runs, culminating in deployments up to Staging, pending Prod approval.
* **Rollback Strategy:** If a deployment fails either in Staging or Prod, we rollback by re-triggering the Jenkins pipeline from the previously known good build, or by running `kubectl rollout undo deployment/sync-service` as an immediate mitigative action.

## 3. Configuration Management
* **Environment-Specific Configs:** We use Kubernetes `ConfigMap` resources for non-sensitive data (e.g., `application-qa.yml`, `application-prod.yml`), mapped to pods either as files or environment variables.
* **Secrets Handling:** Sensitive data (MongoDB connection strings, API keys) is never checked into source control. We utilize **GCP Secret Manager** integrated with GKE (e.g., via the External Secrets Operator or Google Secret Manager Kubernetes provider). At runtime, these secrets are injected securely as environment variables or mounted files for the Spring Boot application configuration.

## 4. Deployment Strategy
* **Chosen Approach:** **Rolling Update**
* **Justification:** For a basic Spring Boot service moving away from raw VMs, a Rolling Update offers an ideal balance of simplicity and a **zero/minimal downtime** deployment. Kubernetes gradually replaces old Pods with new ones, ensuring at least one instance is always serving traffic. While Blue/Green is excellent for instant cutover and immediate rollbacks, it requires keeping 2x the infrastructure running during deployment, which conflicts with our **Cost-Optimization (Startup)** constraints.
* **Zero Downtime Approach:** Achieved by configuring readiness constraints. We utilize Kubernetes `readinessProbe` and `livenessProbe` (polling Spring Boot Actuator endpoints). Kubernetes will only route traffic to the newly created Pods once the application is genuinely ready to handle requests, preventing dropped connections.
