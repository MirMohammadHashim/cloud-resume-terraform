# Serverless Resume Website (Terraform on AWS)

My resume as a website, built and deployed entirely with Terraform.

Live site: https://d1kug8wsb5v8mn.cloudfront.net

## What it does

- The resume page is stored in a private S3 bucket.
- CloudFront serves it over HTTPS. Only CloudFront can read the bucket (Origin Access Control).
- The footer shows a visitor counter. The page calls an API, a Lambda function adds 1 in DynamoDB, and the new number comes back.

## Architecture

```mermaid
flowchart LR
  V[Visitor browser] --> CF[CloudFront]
  CF --> S3[(S3 private bucket)]
  V --> API[API Gateway]
  API --> L[Lambda Python]
  L --> D[(DynamoDB counter)]
```
## AWS services

S3, CloudFront, API Gateway (HTTP API), Lambda, DynamoDB, IAM

## Files

- version.tf: Terraform and provider versions, S3 remote state
- variable.tf: project and environment names
- main.tf: DynamoDB table
- lambda.tf: Lambda function and its least-privilege IAM role
- apigateway.tf: API with CORS and the GET /count route
- s3.tf: private bucket and the index.html upload
- cloudfront.tf: CDN, access control and bucket policy
- output.tf: site URL, API URL, distribution ID
- src/handler.py: the Lambda code
- website/index.html: the resume page
- reset-counter.sh: resets the visitor counter to zero

## How to run

1. Install Terraform and configure AWS credentials.
2. Run: terraform init
3. Run: terraform apply
4. Open the site_url from the outputs.

## What I learned

- Writing a whole serverless stack as code
- Keeping the S3 bucket private and serving it through CloudFront
- Giving Lambda only the one DynamoDB permission it needs
- Storing Terraform state remotely in S3 with locking
