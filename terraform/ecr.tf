resource "aws_ecr_repository" "docker_repo" {
  name                 = var.ecr_repo
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "Insight-Agent ECR Repository"
  }
}