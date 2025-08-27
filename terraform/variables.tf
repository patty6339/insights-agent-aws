variable "region" {
  type        = string
  description = "AWS region for Lambda & ECR (e.g., us-east-1)."
  default     = "us-east-1"
}

variable "ecr_repo" {
  type        = string
  description = "ECR repository name."
  default     = "insight-agent"
}

variable "function_name" {
  type        = string
  description = "Lambda function name."
  default     = "insight-agent"
}

variable "image_uri" {
  type        = string
  description = "Fully qualified container image URI (passed by CI)."
  default     = "123456789012.dkr.ecr.us-east-1.amazonaws.com/insight-agent:dev"
}

variable "github_owner" {
  type        = string
  description = "GitHub org/user name (for OIDC)."
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name (for OIDC)."
}
