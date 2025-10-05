variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "nomad-cluster"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "nomad_server_instance_type" {
  description = "Instance type for Nomad server"
  type        = string
  default     = "t3.small"
}

variable "nomad_client_instance_type" {
  description = "Instance type for Nomad clients"
  type        = string
  default     = "t3.small"
}

variable "nomad_client_count" {
  description = "Number of Nomad client nodes"
  type        = number
  default     = 1
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH to instances"
  type        = string
  default     = "4.240.39.195/32"  # Change this to your IP for better security
}

variable "nomad_version" {
  description = "Version of Nomad to install"
  type        = string
  default     = "1.7.3"
}

variable "consul_version" {
  description = "Version of Consul to install"
  type        = string
  default     = "1.17.1"
}

variable "my_ip" {
  description = "Your IP address for accessing Nomad UI"
  type        = string
  default     = "4.240.39.195/32"  # Change this to your IP for better security
}