# --- Find the current Python 3.11 / Amazon Linux 2023 platform ---
data "aws_elastic_beanstalk_solution_stack" "python311" {
  most_recent = true
  name_regex  = "^64bit Amazon Linux 2023.*running Python 3\\.11$"
}

# --- The application (empty shell — no code yet) ---
resource "aws_elastic_beanstalk_application" "app" {
  name        = "cs446-art-gallery"
  description = "Art Gallery web app — Flask + DynamoDB + S3, deployed via Elastic Beanstalk"
}

# --- The environment (this is what stands up the ALB + ASG + EC2s) ---
resource "aws_elastic_beanstalk_environment" "env" {
  name                = "cs446-art-gallery-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = data.aws_elastic_beanstalk_solution_stack.python311.name

  # IAM instance profile + service role, both created manually in the
  # console, Terraform just points at them by name.
  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = var.eb_ec2_instance_profile_name
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = var.eb_instance_type
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "ServiceRole"
    value     = var.eb_service_role_name
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "LoadBalancerType"
    value     = "application"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment:process:default"
    name      = "Port"
    value     = "8000"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MinSize"
    value     = "2"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MaxSize"
    value     = "4"
  }

  setting {
    namespace = "aws:autoscaling:trigger"
    name      = "MeasureName"
    value     = "CPUUtilization"
  }

  setting {
    namespace = "aws:autoscaling:trigger"
    name      = "UpperThreshold"
    value     = "70"
  }

  setting {
    namespace = "aws:autoscaling:trigger"
    name      = "LowerThreshold"
    value     = "30"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "S3_BUCKET_URL"
    value     = "https://${var.bucket_name}.s3.${var.aws_region}.amazonaws.com"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DYNAMODB_TABLE"
    value     = var.table_name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "APP_REGION"
    value     = var.aws_region
  }

  tags = { Name = "cs446-art-gallery-env" }
}
