variable ami {
  description = "The AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0055977a6e828a4f4"
}

variable instance_type {
  description = "The instance type for the EC2 instance"
  type        = string
  default     = "t3.small"
}

variable zone_id {
  description = "The Route 53 zone ID for the frontend application"
  type        = string
  default     = "Z01214421PKKTLXAI5VN5"
}

variable components {
  description = "The number of EC2 instances to create"
  default     = {
    "mysql" = ""
    "redis" = ""
    "rabbitmq" = ""
    "mongodb" = ""
  }
}

variable vpc_security_group_id {
  default = ["sg-02d2ebc3b9af4f158"]
}