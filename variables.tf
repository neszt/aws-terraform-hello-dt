variable "aws_region" {
  description = "AWS region for the demo resources."
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Prefix used for resource names and tags."
  type        = string
  default     = "telekom-k3s-demo"
}

variable "instance_type" {
  description = "EC2 instance type used for the single-node k3s cluster."
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "EC2 root volume size in GiB."
  type        = number
  default     = 12
}

variable "web_allowed_cidrs" {
  description = "IPv4 CIDR ranges allowed to access the demo website on TCP/30080."
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = length(var.web_allowed_cidrs) > 0 && alltrue([for cidr in var.web_allowed_cidrs : can(cidrnetmask(cidr))])
    error_message = "web_allowed_cidrs must contain at least one valid IPv4 CIDR range."
  }
}
