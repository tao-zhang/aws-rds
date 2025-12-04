variable "allowed_ip" {
  description = "CIDR block allowed to access the RDS instance"
  type        = string
  default     = "0.0.0.0/0" # Update to your IP for tighter security
}
