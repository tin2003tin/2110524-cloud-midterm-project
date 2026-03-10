variable "region" {
  description = "AWS region"
  type        = string
}


variable "ami" {
  description = "AMI"
  type        = string
}

variable "iam_user_name" {
  description = "IAM user for WordPress S3 access"
  type        = string
}

variable "availability_zone_a" {
  description = "Primary AWS availability zone"
  type        = string
}

variable "availability_zone_b" {
  description = "Secondary AWS availability zone"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "bucket_name" {
  description = "S3 bucket name for media storage"
  type        = string
}

variable "database_name" {
  description = "WordPress database name"
  type        = string
}

variable "database_user" {
  description = "WordPress database user"
  type        = string
}

variable "database_pass" {
  description = "WordPress database password"
  type        = string
  sensitive   = true
}

variable "admin_user" {
  description = "WordPress admin username"
  type        = string
}

variable "admin_pass" {
  description = "WordPress admin password"
  type        = string
  sensitive   = true
}

variable "ssh_public_key_name" {
  description = "SSH public key Name"
  type        = string
}


variable "ssh_public_key" {
  description = "SSH public key"
  type        = string
}
