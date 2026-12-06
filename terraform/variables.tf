variable "aws_region" {
  description = "AWS Region for the lab (Mumbai is ap-south-1)."
  type        = string
  default     = "ap-south-1"
}

variable "key_name" {
  description = "Existing EC2 key pair name. Never commit its private key."
  type        = string
}

variable "admin_cidr" {
  description = "Your current public IPv4 address in /32 form, e.g. 203.0.113.10/32."
  type        = string
}

variable "instance_type" {
  description = "Small instructor-approved instance type. Check current pricing and account eligibility."
  type        = string
  default     = "t3.micro"
}
