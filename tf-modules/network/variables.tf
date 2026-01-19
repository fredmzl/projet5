variable "name_prefix" {
  description = "standard prefix for names"
  type        = string
}

variable "common_tags" {
  description = "standard tags to apply everywhere"
  type        = map(string)
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrsubnet(var.vpc_cidr, 8, 0))
    error_message = "The provided VPC CIDR block is not valid."
  }
}
