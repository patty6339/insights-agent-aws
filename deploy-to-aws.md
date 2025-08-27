# Deploy to AWS - Complete Guide

This guide walks you through deploying the Insight-Agent FastAPI application to AWS using Lambda, ECR, and API Gateway with Terraform and GitHub Actions.

## Prerequisites

### 1. AWS Account Setup
- AWS account with administrative access
- AWS CLI installed and configured
- Terraform >= 1.5.0 installed

### 2. Local Tools
```bash
# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Verify installations
aws --version
terraform --version
```

### 3. GitHub Repository
- Fork or clone this repository
- Ensure you have admin access to configure secrets

## Step 1: AWS Account Configuration

### Configure AWS CLI
```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Default region: us-east-1
# Default output format: json
```

### Verify AWS Access
```bash
aws sts get-caller-identity
```

## Step 2: Terraform Configuration

### Configure Variables
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
# REQUIRED
region        = "us-east-1"          # Your preferred AWS region
github_owner  = "your-github-username"  # Your GitHub username/org
github_repo   = "insights-agent-aws"    # Your repository name

# OPTIONAL
ecr_repo      = "insight-agent"      # ECR repository name
function_name = "insight-agent"      # Lambda function name
```

### Initialize and Deploy Infrastructure
```bash
# Initialize Terraform
terraform init

# Plan deployment (review changes)
terraform plan -var-file="terraform.tfvars"

# Apply infrastructure
terraform apply -var-file="terraform.tfvars"
```

**Important Outputs:**
After successful deployment, note these outputs:
- `api_gateway_url`: Your API endpoint URL
- `github_actions_role_arn`: IAM role ARN for GitHub Actions
- `ecr_repository_url`: ECR repository URL

## Step 3: GitHub Actions Configuration

### Required Repository Secrets
Go to your GitHub repository → Settings → Secrets and variables → Actions

Add these secrets:

| Secret Name | Value | Example |
|-------------|-------|---------|
| `github_actions_role_arn` | IAM role ARN from Terraform output | `arn:aws:iam::371246241807:role/insight-agent-github-actions` |
| `AWS_REGION` | AWS region | `us-east-1` |
| `ECR_REPOSITORY` | ECR repository name | `insight-agent` |

### Get Values from Terraform
```bash
# Get GitHub Actions role ARN
terraform output github_actions_role_arn

# Get ECR repository name
terraform output ecr_repository_url
```

## Step 4: Deploy Application

### Automatic Deployment
Push to main branch to trigger deployment:
```bash
git add .
git commit -m "Deploy to AWS"
git push origin main
```

### Manual Deployment (Alternative)
If you prefer manual deployment:

```bash
# Get AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Build and push image
IMAGE_URI="$AWS_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/insight-agent:latest"
docker build -t $IMAGE_URI .
docker push $IMAGE_URI

# Update Lambda function
aws lambda update-function-code \
  --function-name insight-agent \
  --image-uri $IMAGE_URI
```

## Step 5: Test Deployment

### Test API Endpoint
```bash
# Get API Gateway URL from Terraform output
API_URL=$(terraform output -raw api_gateway_url)

# Test the analyze endpoint
curl -X POST "$API_URL/analyze" \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello world from AWS Lambda!"}'
```

Expected response:
```json
{
  "original_text": "Hello world from AWS Lambda!",
  "word_count": 5,
  "character_count": 30,
  "character_count_no_spaces": 25,
  "note": "MVP analysis; extend here with sentiment/LLM later."
}
```

### Monitor Deployment
```bash
# Check Lambda function status
aws lambda get-function --function-name insight-agent

# View Lambda logs
aws logs describe-log-groups --log-group-name-prefix "/aws/lambda/insight-agent"

# Tail logs (replace LOG_GROUP with actual name)
aws logs tail /aws/lambda/insight-agent --follow
```

## Step 6: Verify GitHub Actions

### Check Workflow Status
1. Go to your GitHub repository
2. Click "Actions" tab
3. Verify the CI/CD workflow completed successfully

### Workflow Troubleshooting
If the workflow fails:

1. **Check secrets**: Ensure all required secrets are set correctly
2. **Verify IAM permissions**: The GitHub Actions role needs ECR and Lambda permissions
3. **Check logs**: Review the GitHub Actions logs for specific errors

Common issues:
- **ECR authentication failed**: Check AWS_ROLE_ARN secret
- **Terraform apply failed**: Verify AWS permissions
- **Docker build failed**: Check Dockerfile syntax

## Step 7: Production Considerations

### Security Enhancements
```bash
# Enable ECR image scanning
aws ecr put-image-scanning-configuration \
  --repository-name insight-agent \
  --image-scanning-configuration scanOnPush=true

# Enable Lambda function logging
aws logs create-log-group --log-group-name /aws/lambda/insight-agent
```

### Monitoring Setup
```bash
# Create CloudWatch alarm for Lambda errors
aws cloudwatch put-metric-alarm \
  --alarm-name "insight-agent-errors" \
  --alarm-description "Lambda function errors" \
  --metric-name Errors \
  --namespace AWS/Lambda \
  --statistic Sum \
  --period 300 \
  --threshold 1 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=FunctionName,Value=insight-agent \
  --evaluation-periods 1
```

### Custom Domain (Optional)
To use a custom domain:

1. **Register domain in Route 53**
2. **Create ACM certificate**
3. **Add custom domain to API Gateway**
4. **Update DNS records**

## Cleanup

### Destroy Infrastructure
```bash
cd terraform
terraform destroy -var-file="terraform.tfvars"
```

### Remove GitHub Secrets
Go to repository Settings → Secrets and remove:
- AWS_ROLE_ARN
- AWS_REGION  
- ECR_REPOSITORY

## Troubleshooting

### Common Issues

**1. Terraform Permission Denied**
```bash
# Check AWS credentials
aws sts get-caller-identity

# Ensure IAM user has required permissions:
# - IAMFullAccess
# - AmazonEC2ContainerRegistryFullAccess
# - AWSLambdaFullAccess
# - AmazonAPIGatewayAdministrator
```

**2. GitHub Actions Authentication Failed**
```bash
# Verify OIDC provider exists
aws iam list-open-id-connect-providers

# Check role trust policy
aws iam get-role --role-name insight-agent-github-actions
```

**3. Lambda Function Not Updating**
```bash
# Check ECR image exists
aws ecr describe-images --repository-name insight-agent

# Manually update function code
aws lambda update-function-code \
  --function-name insight-agent \
  --image-uri YOUR_ECR_URI
```

**4. API Gateway 502 Error**
```bash
# Check Lambda function logs
aws logs filter-log-events \
  --log-group-name /aws/lambda/insight-agent \
  --start-time $(date -d '10 minutes ago' +%s)000
```

### Support Resources
- [AWS Lambda Documentation](https://docs.aws.amazon.com/lambda/)
- [API Gateway Documentation](https://docs.aws.amazon.com/apigateway/)
- [ECR Documentation](https://docs.aws.amazon.com/ecr/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## Cost Estimation

**Monthly costs (approximate):**
- Lambda: $0.20 per 1M requests + $0.0000166667 per GB-second
- API Gateway: $1.00 per million API calls
- ECR: $0.10 per GB per month for storage
- Data transfer: $0.09 per GB

**Example for 100K requests/month:**
- Lambda: ~$2.00
- API Gateway: ~$0.10
- ECR: ~$0.50
- **Total: ~$2.60/month**

For detailed pricing, use the [AWS Pricing Calculator](https://calculator.aws).