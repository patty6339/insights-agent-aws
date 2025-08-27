# Insight-Agent Project Documentation

## Project Overview

**Insight-Agent** is a minimal FastAPI microservice that provides text analysis capabilities through a single REST endpoint. This MVP demonstrates modern cloud-native development practices with secure CI/CD deployment to Amazon Web Services (AWS).

## Core Functionality

### API Endpoint
- **POST /analyze** - Analyzes text input and returns:
  - Original text
  - Word count
  - Character count (with spaces)
  - Character count (without spaces)
  - Analysis note

### Example Request/Response
```bash
curl -X POST "https://your-api-gateway-url/prod/analyze" \
  -H "Content-Type: application/json" \
  -d '{"text": "Hello world!"}'
```

```json
{
  "original_text": "Hello world!",
  "word_count": 2,
  "character_count": 12,
  "character_count_no_spaces": 11,
  "note": "MVP analysis; extend here with sentiment/LLM later."
}
```

## Project Structure

```
insight-agent/
├── app/                    # FastAPI application
│   ├── main.py            # API implementation
│   ├── requirements.txt   # Python dependencies
│   └── tests/
│       └── test_app.py    # Unit tests
├── terraform/             # Infrastructure as Code
│   ├── main.tf           # Main Terraform config
│   ├── variables.tf      # Input variables
│   ├── ecr.tf            # ECR container registry
│   ├── lambda.tf         # Lambda function & API Gateway
│   ├── iam.tf            # IAM roles & permissions
│   ├── wif.tf            # GitHub OIDC provider
│   └── terraform.tfvars.example # Configuration template
├── .github/workflows/
│   └── cicd.yml          # GitHub Actions CI/CD pipeline
├── Dockerfile            # Container image definition
├── Makefile             # Local development commands
└── ruff.toml            # Python linting configuration
```

## Technology Stack

### Application
- **FastAPI**: Modern Python web framework with automatic OpenAPI docs
- **Pydantic**: Data validation and serialization
- **Uvicorn**: ASGI server for production deployment

### Infrastructure
- **AWS Lambda**: Serverless container platform
- **Amazon ECR**: Container image storage
- **API Gateway**: HTTP API endpoint
- **Terraform**: Infrastructure provisioning
- **GitHub Actions**: CI/CD automation

### Security Features
- **GitHub OIDC**: Keyless authentication from GitHub to AWS
- **IAM roles**: Secure access control with least privilege
- **Lambda runtime**: Security-hardened container environment
- **Minimal base image**: Reduced attack surface

## Development Workflow

### Local Development
1. **Install dependencies**: `pip install -r app/requirements.txt`
2. **Run tests**: `pytest app/tests/`
3. **Start server**: `uvicorn app.main:app --reload`
4. **Access docs**: http://localhost:8000/docs

### CI/CD Pipeline
1. **Trigger**: Push to `main` branch
2. **Test**: Lint with Ruff, run pytest
3. **Build**: Create Docker image with commit SHA tag
4. **Deploy**: Push to ECR, update Lambda function via Terraform

## Expected Behavior

### Successful Deployment
- Service accessible via public API Gateway endpoint
- Automatic scaling from 0 to handle traffic
- Container logs available in CloudWatch
- OpenAPI documentation at `/docs` endpoint

### Error Handling
- **422**: Invalid input (empty text, malformed JSON)
- **400**: Processing errors
- **502**: Lambda function errors

## Configuration Requirements

### GitHub Secrets
- `AWS_ROLE_ARN`: IAM role ARN for GitHub Actions
- `AWS_REGION`: Deployment region (e.g., us-east-1)
- `ECR_REPOSITORY`: ECR repository name

### Terraform Variables
Copy `terraform/terraform.tfvars.example` and configure:
- `region`: AWS region
- `github_owner`: GitHub username/organization
- `github_repo`: Repository name
- `ecr_repo`: ECR repository name
- `function_name`: Lambda function name

## Extension Points

The current MVP provides a foundation for advanced text analysis:

1. **Sentiment Analysis**: Integrate ML models for emotion detection
2. **Language Detection**: Multi-language support
3. **Entity Recognition**: Extract names, places, organizations
4. **Summarization**: Generate text summaries
5. **Batch Processing**: Handle multiple texts simultaneously

## Security Considerations

- Service accessible via public API Gateway with HTTPS
- All infrastructure provisioned with least-privilege principles
- Lambda runtime provides secure container environment
- No long-lived AWS keys in CI/CD (uses OIDC)
- Regular security updates via base image rebuilds

## Monitoring & Observability

- **Lambda metrics**: Request count, duration, error rate in CloudWatch
- **Container logs**: Application logs in CloudWatch Logs
- **API Gateway metrics**: Request/response metrics and logging
- **Tracing**: Request tracing available via AWS X-Ray integration

## Cost Optimization

- **Scale-to-zero**: No charges when idle
- **Pay-per-request**: Only charged for actual usage
- **Minimal resources**: 256MB memory, 30s timeout default
- **Efficient container**: Lambda runtime optimized for cold starts