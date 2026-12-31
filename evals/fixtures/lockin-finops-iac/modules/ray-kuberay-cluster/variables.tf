variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the KubeRay node pools."
  default     = "us-central1-a"
}

variable "cluster_name" {
  type        = string
  description = "Target GKE cluster name."
}

variable "org_id" {
  type        = string
  description = "Tenant organization identifier."
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.org_id))
    error_message = "org_id must be lowercase alphanumeric with hyphens (3-32 chars)."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment."
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of dev, staging, prod, ephemeral."
  }
}

variable "owner" {
  type        = string
  description = "Team or service owner."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center."
}

variable "workload_id" {
  type        = string
  description = "Workload identifier."
}

variable "model_id" {
  type        = string
  description = "Model identifier."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "none"
}

variable "head_machine_type" {
  type        = string
  description = "Machine type for the KubeRay head node."
  default     = "e2-standard-4"
}

variable "worker_machine_type" {
  type        = string
  description = "Machine type for KubeRay GPU worker nodes."
  default     = "g2-standard-8"
}

variable "worker_gpu_type" {
  type        = string
  description = "GPU accelerator type for KubeRay workers."
  default     = "nvidia-l4"
}

variable "worker_gpu_count" {
  type        = number
  description = "GPUs per KubeRay worker node."
  default     = 1
}

variable "spot_workers" {
  type        = bool
  description = "Provision KubeRay GPU workers as Spot VMs."
  default     = true
}

variable "min_worker_nodes" {
  type        = number
  description = "Minimum GPU worker nodes (must be 0 in ephemeral environments)."
  default     = 0
  validation {
    condition     = var.environment != "ephemeral" || var.min_worker_nodes == 0
    error_message = "Ephemeral environments must enforce scale-to-zero (min_worker_nodes = 0)."
  }
}

variable "max_worker_nodes" {
  type        = number
  description = "Maximum GPU worker nodes."
  default     = 8
}
