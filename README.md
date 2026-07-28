# Art Gallery

A small Flask app for browsing paintings — a homepage grid and a detail page per painting (title, artist, year, description, image). Deployed on AWS using Elastic Beanstalk, DynamoDB, and S3.

## Architecture

- **Flask** serves the app and reads painting metadata from DynamoDB.
- **DynamoDB** stores painting metadata (`title`, `artist`, `year`, `description`, `image_key`).
- **S3** stores the painting images. The browser loads images directly from S3 — the app only builds the URL, it never touches S3 itself.
- **Elastic Beanstalk** provisions and manages the EC2 instances, an Application Load Balancer, and Auto Scaling (min 2 / max 4 instances on CPU utilization).

## Project structure

```
app.py                  # Flask app — routes and DynamoDB queries
requirements.txt        # Python dependencies
Procfile                # Gunicorn startup command for Elastic Beanstalk
templates/               # index, detail, and 404 pages
static/css/              # stylesheet
terraform/                # Infrastructure as code — see terraform/README.md
```

## Environment variables

| Variable | Description |
|---|---|
| `S3_BUCKET_URL` | Base URL of the S3 bucket holding painting images (no trailing slash) |
| `DYNAMODB_TABLE` | DynamoDB table name |
| `APP_REGION` | AWS region the table/bucket live in |

Locally, these load from a `.env` file (copy `.env.example` → `.env` and fill in your values). On Elastic Beanstalk, they're set as environment properties on the environment — see `terraform/README.md`.

## Running locally

```bash
python -m venv venv
source venv/bin/activate      # or venv\Scripts\activate on Windows
pip install -r requirements.txt
cp .env.example .env          # then edit with your bucket/table values
aws configure                 # needs read access to the DynamoDB table
python app.py                 # http://127.0.0.1:5000
```

## Deploying

See `terraform/README.md` for infrastructure setup and deployment steps.

## Data model

DynamoDB table, partition key `id` (Number):

| Attribute | Type |
|---|---|
| `id` | Number |
| `title` | String |
| `artist` | String |
| `year` | String |
| `description` | String |
| `image_key` | String — must match a filename uploaded to the S3 bucket |

## Credits

Application code adapted from [Art-Gallery-web-app — AWS Elastic Beanstalk, DynamoDB and S3](https://github.com/Arwa-bedair/Art-Gallery-web-app---AWS-Elastic-Beanstalk-DynamoDB-and-S3)
