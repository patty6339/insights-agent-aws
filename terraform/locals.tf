locals {
  repo_image_name = "insight-agent"
  ecr_repo_url    = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.region}.amazonaws.com/${var.ecr_repo}"
}
