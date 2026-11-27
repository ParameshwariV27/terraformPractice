variable "ami" {
  type        = string
  description = "AMI value"
  default     = "ami-0593d733c2fc5bd2e"
}
variable "instance_type" {
  type        = string
  description = "Instance type"
  default     = "t3.micro"
}
variable "cidr_blocks" {
  type        = string
  description = "cidr blocks"
  default     = "10.2.0.0/16"
}
