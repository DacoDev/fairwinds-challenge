#!/usr/bin/env bash

set -e

echo "Dale's Fairwinds Challenge - One-Click Deployment"
echo "====================================================="
echo "Default TF vars are set to us-west-2"
echo ""

echo "Checking prerequisites..."

if ! command -v docker &> /dev/null; then
    echo "Docker not found. Please install Docker first."
    exit 1
fi

if ! command -v terraform &> /dev/null; then
    echo "Terraform not found. Please install Terraform first."
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo "AWS CLI not found. Please install AWS CLI first."
    exit 1
fi

# Check that AWS was configured and user has access to the account
echo "Checking AWS credentials..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo "AWS CLI is not configured. Please run 'aws configure' first."
    exit 1
fi

account_id=$(aws sts get-caller-identity --query Account --output text)
aws_region=$(aws configure get region)

echo "AWS Account ID: $account_id"
echo "AWS Region: $aws_region"
echo ""

cd terraform

# Stage 1: Create infrastructure (EKS, VPC, ECR) but not K8s workloads since we are using a local 
# Docker image that will be pushed to ECR but the ECR wont exist yet since it's defined in the TF
echo "Stage 1: Provisioning infrastructure (EKS, VPC, ECR)..."
terraform init
terraform apply -auto-approve \
  -target=module.vpc \
  -target=module.eks \
  -target=aws_ecr_repository.fairwinds_challenge \
  -target=aws_ecr_lifecycle_policy.fairwinds_challenge \
  -target=aws_subnet.eks-controlplane-1 \
  -target=aws_subnet.eks-controlplane-2 \
  -target=aws_subnet.eks-controlplane-3 \
  -target=aws_iam_policy.aws_load_balancer_controller \
  -target=aws_iam_role.aws_load_balancer_controller \
  -target=aws_iam_role_policy_attachment.aws_load_balancer_controller \
  -target=helm_release.aws_load_balancer_controller

echo ""
echo "Getting ECR repository URL..."
ecr_url=$(terraform output -raw ecr_repository_url)
echo "ECR Repository: $ecr_url"

echo ""
echo "Logging into ECR..."
aws ecr get-login-password --region $aws_region | docker login --username AWS --password-stdin $ecr_url

# Build and push Docker image from local django-site directory
echo ""
echo "Building and pushing Docker image for linux/amd64..."
cd ../django-site
docker build --platform linux/amd64 -t fairwinds-challenge:latest .
docker tag fairwinds-challenge:latest $ecr_url:latest
docker push $ecr_url:latest

# Deploy Kubernetes workloads with ECR image that was just pushed
cd ../terraform
echo ""
echo "Deploying application to Kubernetes..."

# Try to apply, handle identity mismatch error seen when pushing to ECR and applying the TF
if ! terraform apply -auto-approve -var="django_image=$ecr_url:latest" 2>&1 | tee /tmp/tf_apply.log; then
  if grep -q "Unexpected Identity Change" /tmp/tf_apply.log; then
    echo ""
    echo "Detected Terraform state issue - fixing..."
    # Remove problematic resources from state
    terraform state rm kubernetes_deployment.fairwinds_challenge 2>/dev/null || true
    terraform state rm kubernetes_service.fairwinds_challenge 2>/dev/null || true
    terraform state rm kubernetes_ingress_v1.fairwinds_challenge 2>/dev/null || true
    
    # Retry apply
    echo "Retrying deployment..."
    terraform apply -auto-approve -var="django_image=$ecr_url:latest"
  else
    echo "Terraform apply failed. Check logs above."
    exit 1
  fi
fi

# Get application URL
echo ""
echo "Deployment complete!"
echo "=================================================="
app_url=$(terraform output -raw django_app_url 2>/dev/null || echo "pending")
echo "Application URL: $app_url"
echo ""
echo "Note: LoadBalancer may take a few minutes to provision."
echo "Run this to check status:"
echo "  kubectl get ingress fairwinds-challenge-ingress"