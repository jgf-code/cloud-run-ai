variable "project_id" {
  description = "GCP project identifier used for all Lang Flow resources."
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
  description = "Container image for the LangFlow Cloud Run service."
  type        = string
}

variable "cloud_run_service_account" {
  description = "Service account email for the Cloud Run execution environment."
  type        = string
}

variable "cloud_run_env" {
  description = "Map of environment variables to inject into the Cloud Run service."
variable "langflow_container_image" {
  description = "Container image reference for the Lang Flow Cloud Run service."
  type        = string
}

variable "langflow_service_account_name" {
  description = "Service account name (without domain) for the Cloud Run service."
  type        = string
  default     = "langflow-runner"
}

variable "langflow_min_instances" {
  description = "Minimum number of Cloud Run instances to keep warm."
  type        = number
  default     = 0
}

variable "langflow_max_instances" {
  description = "Maximum number of Cloud Run instances."
  type        = number
  default     = 5
}

variable "langflow_env_vars" {
  description = "Environment variables for the Lang Flow Cloud Run service."
  type        = map(string)
  default     = {}
}

variable "cloud_run_cpu" {
  description = "vCPU allocation for the container."
  type        = string
  default     = "2"
}

variable "cloud_run_memory" {
  description = "Memory allocation for the container."
  type        = string
  default     = "2Gi"
}

variable "cloud_run_min_instances" {
  description = "Minimum number of Cloud Run instances to keep warm."
  type        = number
  default     = 0
}

variable "cloud_run_max_instances" {
  description = "Maximum number of Cloud Run instances."
  type        = number
  default     = 10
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

variable "function_environment" {
  description = "Environment variables for the Cloud Function."
  type        = map(string)
  default     = {}
}

variable "additional_labels" {
  description = "Additional labels to attach to resources."
  type = string
  default = ""
}
  
variable "langflow_function_name" {
  description = "Name for the Lang Flow helper Cloud Function."
  type        = string
  default     = "langflow-hooks"
}

variable "langflow_function_entry_point" {
  description = "Entrypoint for the Lang Flow Cloud Function."
  type        = string
  default     = "main"
}

variable "langflow_function_runtime" {
  description = "Runtime for the Lang Flow Cloud Function."
  type        = string
  default     = "python311"
}

variable "langflow_function_bucket_name" {
  description = "GCS bucket that stores the Lang Flow function source archive."
  type        = string
}

variable "langflow_function_source_object" {
  description = "Name of the Lang Flow function source archive object."
  type        = string
}

variable "labels" {
  description = "Common labels applied to all Lang Flow resources."
  type        = map(string)
  default     = {}
}
