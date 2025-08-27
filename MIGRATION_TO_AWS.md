# Migration from GCP to AWS

## Service Mappings

| GCP Service | AWS Service | Purpose |
|-------------|-------------|---------|
| Cloud Run | AWS Lambda + API Gateway | Serverless container runtime |
| Artifact Registry | Amazon ECR | Container image registry |
| Workload Identity Federation | GitHub OIDC Provider | Secure CI/CD authentication |
| IAM Service Accounts | IAM Roles | Identity and access management |

## Key Changes Made

### Terraform Configuration
- **Provider**: Changed from `google` to `aws`
- **Variables**: Updated to use AWS-specific parameters (region, ECR repo, etc.)
- **Resources**: Converted all GCP resources to AWS equivalents

### Infrastructure Files
- `versions.tf`: Updated to use AWS provider
- `variables.tf`: Replaced GCP variables with AWS equivalents
- `main.tf`: Updated data sources for AWS
- `cloud_run.tf` → `lambda.tf`: Lambda function + API Gateway configuration
- `artifact_registry.tf` → `ecr.tf`: ECR repository configuration
- `iam.tf`: AWS IAM roles for Lambda execution and GitHub Actions
- `wif.tf`: GitHub OIDC provider for AWS
- `apis.tf`: Removed (AWS services enabled by default)

### Application Changes
- **Dockerfile**: Updated to use AWS Lambda Python runtime base image
- **Lambda Handler**: Added `lambda_handler.py` with Mangum adapter
- **Requirements**: Added `mangum` for FastAPI-Lambda integration

### CI/CD Pipeline
- **GitHub Actions**: Updated to use AWS authentication and ECR
- **Secrets**: Changed from GCP to AWS secrets (role ARN, region, ECR repo)

## Required GitHub Secrets

Update your repository secrets:

```
AWS_ROLE_ARN=arn:aws:iam::ACCOUNT_ID:role/insight-agent-github-actions
AWS_REGION=us-east-1
ECR_REPOSITORY=insight-agent
```

## Deployment Steps

1. **Configure AWS credentials locally**
2. **Update terraform.tfvars** with your values
3. **Run Terraform**:
   ```bash
   cd terraform
   terraform init
   terraform apply
   ```
4. **Update GitHub repository secrets**
5. **Push to main branch** to trigger deployment

## API Endpoint

After deployment, your API will be available at:
```
https://API_ID.execute-api.REGION.amazonaws.com/prod/analyze
```

The endpoint URL will be output by Terraform as `api_gateway_url`.