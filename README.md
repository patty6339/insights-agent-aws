# Insight-Agent (MVP)

A tiny FastAPI service with one endpoint `POST /analyze` that counts words and characters.
Deployed to **AWS Lambda**, images stored in **ECR**, all infra in **Terraform**, and CI/CD via **GitHub Actions** using **OIDC** (no long-lived keys).

## Architecture Overview

[GitHub Actions] --OIDC--> [AWS IAM] -> [GitHub Actions Role]
| |
|---- docker build/push ----------> ECR
|---- terraform apply ------------> Lambda + API Gateway
^
(Clients) --- HTTPS ----- |


- **AWS Lambda**: serverless container runtime for the API.
- **ECR**: stores the built Docker image.
- **IAM & OIDC**: secure CI auth without keys; API Gateway provides public HTTPS endpoint.
- **Terraform**: provisions ECR repo, IAM roles, OIDC, Lambda, API Gateway.

## Design Decisions

- **FastAPI** for quick JSON API, automatic validation & OpenAPI.
- **AWS Lambda** chosen for speed, scale-to-zero, low ops overhead.
- **Security**: 
  - GitHub CI uses **OIDC**; no long-lived AWS keys.
  - Container runs with minimal Lambda runtime.
  - API Gateway provides managed HTTPS endpoint.
- **Pipeline**: push to `main` → lint/test → build & push → terraform apply with new image URI.

## Setup & Deployment (Step-by-step)

1. **Prereqs**
   - AWS account with appropriate permissions; `aws-cli` & Terraform installed.

2. **Configure variables**
   - Copy `terraform/terraform.tfvars.example` → `terraform/terraform.tfvars`
   - Fill `region`, `github_owner`, `github_repo`.

3. **Bootstrap Terraform locally (one-time)**
   ```bash
   cd terraform
   terraform init
   terraform apply -var-file="terraform.tfvars"
    ```

## Local Dev

make test
make build
make run
# curl localhost:8080/analyze -d '{"text":"hello world"}' -H 'content-type: application/json'

## AWS Services Used

- **AWS Lambda**: Serverless compute for the FastAPI application
- **Amazon ECR**: Container registry for Docker images
- **API Gateway**: HTTP API endpoint with Lambda integration
- **IAM**: Roles and policies for secure access
- **GitHub OIDC**: Federated authentication for CI/CD
# insights-agent-aws
