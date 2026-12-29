variable "project_id" {
  description = "GCP project identifier used for all resources."
  type        = string
}

variable "region" {
  description = "Primary region for Cloud Run and Cloud Functions."
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Short environment name (e.g., dev, prod)."
  type        = string
  default     = "dev"
}

variable "credentials_file" {
  description = "Optional path to a service account JSON key file."
  type        = string
  default     = null
}

variable "cloud_run_image" {
  description = "Container image for the N8N Cloud Run service."
  type        = string
}

variable "cloud_run_service_account" {
  description = "Service account email for the Cloud Run execution environment."
  type        = string
}

variable "vpc_connector" {
  description = "Optional fully qualified name of a Serverless VPC connector."
  type        = string
  default     = null
}

variable "cloud_run_max_instances" {
variable "n8n_container_image" {
  description = "Container image reference for the N8N Cloud Run service."
  type        = string
}

variable "n8n_service_account_name" {
  description = "Service account name (without domain) for the Cloud Run service."
  type        = string
  default     = "n8n-runner"
}

variable "n8n_min_instances" {
  description = "Minimum number of Cloud Run instances to keep warm."
  type        = number
  default     = 0
}

variable "n8n_max_instances" {
  description = "Maximum number of Cloud Run instances."
  type        = number
  default     = 5
}

variable "cloud_run_env" {
  description = "Map of environment variables to inject into the Cloud Run service."
  type        = map(string)
  default     = {}
}

variable "invoker_members" {
  description = "IAM members granted Cloud Run invocation permissions."
  type        = list(string)
  default     = ["allUsers"]
}

variable "function_bucket" {
  description = "GCS bucket used to store Cloud Function source archives."
  type        = string
}

variable "function_entry_point" {
  description = "Entry point function name for the Cloud Function."
  type        = string
  default     = "handle"
}

variable "pubsub_topic" {
  description = "Fully qualified Pub/Sub topic ID that triggers the Cloud Function."
  type        = string
}

variable "additional_labels" {
  description = "Additional labels to attach to resources."
  type = string
}
variable "n8n_function_name" {
  description = "Name for the N8N helper Cloud Function (2nd gen)."
  type        = string
  default     = "n8n-background-worker"
}

variable "n8n_function_entry_point" {
  description = "Python entrypoint for the helper Cloud Function."
  type        = string
  default     = "main"
}

variable "n8n_function_runtime" {
  description = "Runtime for the helper Cloud Function."
  type        = string
  default     = "python311"
}

variable "n8n_function_bucket_name" {
  description = "GCS bucket that stores the function source archive."
  type        = string
}

variable "n8n_function_source_object" {
  description = "Name of the source archive object uploaded to the bucket."
  type        = string
}

variable "labels" {
  description = "Common labels applied to all resources."
  type        = map(string)
  default     = {}
}
