variable "project" {
  description = "oc Projet 5 exercice 1 - AWS EC2 instance hands-on"
  type        = string
  default     = "oc-p5-ex1"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "owner" {
  description = "Owner of the resources"
  type        = string
  default     = "oc-student"
}

variable "my_public_ip" {
  description = "Your public IP address in CIDR notation (e.g., 203.0.113.0/24)"
  type        = string
}