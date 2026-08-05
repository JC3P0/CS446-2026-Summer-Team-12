# Art Gallery

CS 446 - Cloud Computing, Summer 2026, Team 12

- Joshua Clemens
- Nur Zein
- Falom Beraki

A small Flask app for browsing paintings - a homepage grid and a detail page per painting (title, artist, year, description, image). Deployed on AWS using Elastic Beanstalk, DynamoDB, and S3.

## Architecture

- **Flask** serves the app and reads painting metadata from DynamoDB.
- **DynamoDB** stores painting metadata (`title`, `artist`, `year`, `description`, `image_key`).
- **S3** stores the painting images. The browser loads images directly from S3 - the app only builds the URL, it never touches S3 itself.
- **Elastic Beanstalk** provisions and manages the EC2 instances, an Application Load Balancer, and Auto Scaling (min 2 / max 4 instances on CPU utilization).

## Project structure

```
app.py                  # Flask app - routes and DynamoDB queries
requirements.txt        # Python dependencies
Procfile                # Gunicorn startup command for Elastic Beanstalk
templates/               # index, detail, and 404 pages
static/css/              # stylesheet
terraform/                # Infrastructure as code - see terraform/README.md
```

## Environment variables

| Variable | Description |
|---|---|
| `S3_BUCKET_URL` | Base URL of the S3 bucket holding painting images (no trailing slash) |
| `DYNAMODB_TABLE` | DynamoDB table name |
| `APP_REGION` | AWS region the table/bucket live in |

Locally, these load from a `.env` file (copy `.env.example` → `.env` and fill in your values). On Elastic Beanstalk, they're set as environment properties on the environment - see `terraform/README.md`.


## Deploying

Full prerequisites and variable reference are in `terraform/README.md`. Once `aws configure` (above) is set up and the DynamoDB table, S3 bucket, and IAM roles already exist:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # fill in your bucket_name, table_name, aws_region
terraform init
terraform plan
terraform apply
```

![terraform apply creating the Elastic Beanstalk application and environment](docs/images/terraform_apply_success.jpg)

This provisions the Elastic Beanstalk application and environment (which in turn creates the ALB, Auto Scaling Group, and EC2 instances). No application code is deployed by this step alone - the environment runs AWS's placeholder Sample Application until code is pushed through the CI/CD pipeline below, or uploaded manually.

Once it's up, the environment reports its own health:

![Elastic Beanstalk environment dashboard reporting health Ok](docs/images/eb_environment_health_ok.jpg)

### Continuous deployment

A push to `main` triggers an AWS CodePipeline pipeline that builds and deploys automatically to the environment above - no manual zip-and-upload needed.

### Tearing down

```bash
terraform destroy
```

![terraform destroy removing the Elastic Beanstalk application and environment](docs/images/terraform_destroy_success.jpg)

Removes the Elastic Beanstalk application/environment and everything it created (ALB, ASG, EC2 instances). The IAM roles, DynamoDB table, and S3 bucket are untouched, none of them are managed by Terraform.

## Data model

DynamoDB table, partition key `id` (Number):

| Attribute | Type |
|---|---|
| `id` | Number |
| `title` | String |
| `artist` | String |
| `year` | String |
| `description` | String |
| `image_key` | String - must match a filename uploaded to the S3 bucket |

## Credits

Application code adapted from [Art-Gallery-web-app - AWS Elastic Beanstalk, DynamoDB and S3](https://github.com/Arwa-bedair/Art-Gallery-web-app---AWS-Elastic-Beanstalk-DynamoDB-and-S3)
