# variables.tf

variable "instance_type" {
  type        = string
  description = "The EC2 hardware instance size for the private application tier"
  default     = "t3.micro"
}

variable "instance_name" {
  type        = string
  description = "The human-readable name tag assigned to the EC2 instances"
  default     = "MultiTierWebServer"
}

variable "db_password" {
  type        = string
  description = "The master password for the private RDS MySQL database instance"
  sensitive   = true # Crucial for interviews: prevents the password from printing in clear text to the terminal log
}
