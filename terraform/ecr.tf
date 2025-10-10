# ECR Repository for Fairwinds Challenge Django application

resource "aws_ecr_repository" "fairwinds_challenge" {
  name                 = "fairwinds-challenge"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = local.common_tags
}

resource "aws_ecr_lifecycle_policy" "fairwinds_challenge" {
  repository = aws_ecr_repository.fairwinds_challenge.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 3 images"
        selection = {
          tagStatus     = "any"
          countType     = "imageCountMoreThan"
          countNumber   = 3
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

output "ecr_repository_url" {
  description = "ECR repository URL for Django image"
  value       = aws_ecr_repository.fairwinds_challenge.repository_url
}

output "docker_login_command" {
  description = "Command to login to ECR"
  value       = "aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.fairwinds_challenge.repository_url}"
}

output "docker_build_and_push_commands" {
  description = "Commands to build and push Docker image to ECR"
  value = <<-EOT
    cd ../django-site
    docker build -t fairwinds-challenge:latest .
    docker tag fairwinds-challenge:latest ${aws_ecr_repository.fairwinds_challenge.repository_url}:latest
    docker push ${aws_ecr_repository.fairwinds_challenge.repository_url}:latest
  EOT
}
