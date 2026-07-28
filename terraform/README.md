# Infrastructure (Terraform)

Provisions the Elastic Beanstalk application and environment (`eb.tf`). The DynamoDB table and S3 bucket are expected to already exist — `dynamodb.tf`/`s3.tf` only reference them, they don't create or destroy them.

## Prerequisites

1. An existing DynamoDB table and S3 bucket (see the root README's data model section).
2. Two IAM roles, created once in the console:
   - An EC2 instance role trusted by `ec2.amazonaws.com`, with `AmazonDynamoDBReadOnlyAccess` and `AWSElasticBeanstalkWebTier` attached.
   - An Elastic Beanstalk service role trusted by `elasticbeanstalk.amazonaws.com`, with `AWSElasticBeanstalkEnhancedHealth` and `AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy` attached. The IAM console's "AWS service → Elastic Beanstalk → Elastic Beanstalk - Environment" use case generates this correctly without hand-writing the trust policy.
3. AWS CLI configured (`aws configure`).

## Deploying

```bash
cp terraform.tfvars.example terraform.tfvars   # fill in your bucket_name, table_name, aws_region
terraform init
terraform plan
terraform apply
```

`terraform apply` creates the Elastic Beanstalk application and environment (which in turn provisions the ALB, Auto Scaling Group, and EC2 instances). No application code is deployed by this step — the environment runs AWS's placeholder Sample Application until code is uploaded (via the console or the CI/CD pipeline).

## Variables

| Variable | Description |
|---|---|
| `aws_region` | Must match where the DynamoDB table and S3 bucket exist |
| `bucket_name` / `table_name` | Existing S3 bucket / DynamoDB table names |
| `eb_ec2_instance_profile_name` / `eb_service_role_name` | Existing IAM role names from the prerequisites above |
| `eb_instance_type` | EC2 instance type Elastic Beanstalk launches (default `t3.micro`) |

## Tearing down

```bash
terraform destroy
```

Removes the Elastic Beanstalk application/environment and everything it created (ALB, ASG, EC2 instances). The IAM roles, DynamoDB table, and S3 bucket are untouched — none of them are managed by Terraform.
