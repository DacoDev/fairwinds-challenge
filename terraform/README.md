# Terraform Infrastructure for Fairwinds Challenge

This directory contains Terraform configurations to provision AWS infrastructure for the Fairwinds interview challenge.

## 📁 Structure

```text
terraform/
├── main.tf              # Main infrastructure configuration
├── variables.tf         # Variable definitions
├── outputs.tf          # Output values
├── providers.tf        # Provider configurations
├── terraform.tfvars    # Default variable values
├── locals.tf           # Local values
├── data.tf             # Data sources
├── versions.tf         # Version constraints
├── README.md           # This file
├── envs/               # Environment-specific configurations
│   ├── dev/
│   ├── prod/
│   └── test/
├── modules/            # Custom Terraform modules
│   ├── network/
│   └── compute/
└── examples/           # Example configurations
```

## 🚀 Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.1
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- AWS account with permissions to create VPC, EKS, EC2 resources

### Initialize Terraform

```bash
cd terraform
terraform init
```

### Plan Infrastructure

```bash
# Using default (dev) configuration
terraform plan

# Using specific environment
terraform plan -var-file="envs/prod/terraform.tfvars"
```

### Apply Infrastructure

```bash
# Development environment
terraform apply -var-file="envs/dev/terraform.tfvars"

# Production environment
terraform apply -var-file="envs/prod/terraform.tfvars"
```

### Configure kubectl

After successful deployment, configure kubectl:

```bash
aws eks update-kubeconfig --region us-east-1 --name fairwinds-challenge-eks
```

### Verify Cluster

```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

## 🏗️ Infrastructure Components

### VPC

- 3 public subnets across 3 availability zones
- 3 private subnets across 3 availability zones
- NAT Gateway for private subnet internet access
- Internet Gateway for public subnet access

### EKS Cluster

- Managed Kubernetes cluster
- Managed node groups with auto-scaling
- IRSA (IAM Roles for Service Accounts) enabled
- Public endpoint access

## 🌍 Environments

### Development (`envs/dev/`)

- Minimal resources
- Single NAT gateway
- Smaller instance types (t3.small)
- 1-2 nodes

### Test (`envs/test/`)

- Medium resources
- Single NAT gateway
- Medium instance types (t3.medium)
- 2-3 nodes

### Production (`envs/prod/`)

- High availability
- Multiple NAT gateways
- Larger instance types (t3.large)
- 3-5 nodes with auto-scaling

## 📝 Variables

Key variables you can customize:

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region | us-west-2 |
| `project_name` | Project name | fairwinds-challenge |
| `environment` | Environment name | dev |
| `vpc_cidr` | VPC CIDR block | 10.0.0.0/16 |
| `eks_cluster_version` | Kubernetes version | 1.31 |
| `node_instance_types` | EC2 instance types | ["t3.medium"] |

## 🔒 Security Considerations

- EKS cluster endpoint is publicly accessible (consider restricting in production)
- Update security groups as needed
- Store sensitive outputs securely
- Use IAM roles with least privilege
- Enable VPC flow logs for auditing

## 🧹 Cleanup

To destroy all resources:

```bash
terraform destroy -var-file="envs/dev/terraform.tfvars"
```

⚠️ **Warning**: This will delete all resources. Ensure you have backups if needed.

## 📚 Additional Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

## 🤝 Contributing

When adding new infrastructure:

1. Update relevant `.tf` files
2. Document changes in this README
3. Test with `terraform plan`
4. Ensure proper tagging using `local.common_tags`

## 📄 License

Part of the Fairwinds Challenge project.
