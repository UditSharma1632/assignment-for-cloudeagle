variable "project_id" {
  description = "The selected GCP Project ID"
  type        = string
  default     = "cloudeagle-prod-service"
}

variable "region" {
  description = "Target region for compute layer"
  type        = string
  default     = "us-central1"
}
