# Default Terraform variables
# Override these values as needed for your environment

aws_region   = "us-west-2"
project_name = "fairwinds-challenge"
environment  = "dev"

# VPC Configuration
vpc_cidr               = "10.0.0.0/16"
private_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
eks_controlplane_cidrs = ["10.0.7.0/24", "10.0.8.0/24", "10.0.9.0/24"]

# EKS Configuration
eks_cluster_version     = "1.33"
node_group_min_size     = 1
node_group_max_size     = 3
node_group_desired_size = 2
node_instance_types     = ["t3a.small"]

# Django Application
# Update this after pushing to ECR: <account-id>.dkr.ecr.<region>.amazonaws.com/fairwinds-challenge:latest
django_image = "fairwinds-challenge:latest"
