variable "aws_region" {
  description = "AWS region — must match where the DynamoDB table and S3 bucket already exist"
  type        = string
  default     = "us-west-1"
}

variable "key_name" {
  description = "Existing EC2 key pair name, only needed for SSH debugging. Leave blank to skip."
  type        = string
  default     = ""
}

variable "bucket_name" {
  description = "Name of the EXISTING S3 bucket. Terraform does not create or manage this bucket, just reads its name"
  type        = string
  default     = "cs446-art-gallery-change-me"
}

variable "table_name" {
  description = "Name of the EXISTING DynamoDB table, Terraform does not create or manage this table, just looks it up"
  type        = string
  default     = "art-gallery-paintings"
}

# --- Elastic Beanstalk (eb.tf) ---

variable "eb_instance_type" {
  description = "EC2 instance type Elastic Beanstalk launches behind the load balancer. t3.micro is free-tier eligible and a bit less prone to CPU-credit throttling under load than the t2.micro used in the EC2 pass."
  type        = string
  default     = "t3.micro"
}

variable "eb_ec2_instance_profile_name" {
  description = "Name of the EXISTING IAM role/instance profile for EB's EC2 instances, reused as-is with one policy added (AWSElasticBeanstalkWebTier). Terraform does not create/modify this, just references it by name, same as bucket_name/table_name."
  type        = string
  default     = "cs-446-ec2-dynamodb-role"
}

variable "eb_service_role_name" {
  description = "Name of the EXISTING IAM role EB itself assumes to manage the ALB/ASG — created manually in the console (custom trust policy for elasticbeanstalk.amazonaws.com with sts:ExternalId=elasticbeanstalk, plus AWSElasticBeanstalkEnhancedHealth + AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy). Terraform does not create this, just references it by name."
  type        = string
  default     = "cs446-eb-service-role"
}
