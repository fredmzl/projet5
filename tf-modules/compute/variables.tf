variable "name_prefix" {
  description = "standard prefix for names"
  type        = string
}

variable "common_tags" {
  description = "standard tags to apply everywhere"
  type        = map(string)
}

variable "ssh_key_file" {
  description = "Path to the SSH public key file"
  type        = string

  validation {
    condition     = can(file(var.ssh_key_file))
    error_message = "The provided SSH key file path is not valid."
  }
}

variable "instance_type" {
  description = "Type of EC2 instance to create"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t3a.micro"], var.instance_type)
    error_message = "Instance type must be one of: t2.micro, t3.micro, t3a.micro."
  }
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the EC2 instance will be launched"
  type        = string
}

variable "subnet_id" {
  description = "ID of the Subnet where the EC2 instance will be placed"
  type        = string
}

variable "ingress_allow_cidr" {
  description = "CIDR block allowed for ingress SSH traffic"
  type        = string
}

variable "egress_allow_cidr" {
  description = "CIDR block allowed for egress traffic"
  type        = string
}