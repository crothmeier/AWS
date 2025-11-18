variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment_name" {
  description = "Environment name prefix (like your homelab hostname)"
  type        = string
  default     = "homelab-dev"

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.environment_name))
    error_message = "Environment name must contain only alphanumeric characters and hyphens."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for VPC (adjust if conflicts with your homelab 192.168.x.x)"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "enable_nat_gateway_ha" {
  description = "Deploy NAT Gateway in each AZ for HA (higher cost: $97.20/mo vs $32.40/mo)"
  type        = bool
  default     = true
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC Flow Logs for traffic analysis (like tcpdump)"
  type        = bool
  default     = true
}
