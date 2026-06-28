# Lesson 5: Infrastructure as Code (Terraform) on AWS

This project demonstrates how to provision a secure, scalable, and modular infrastructure on AWS using Terraform. It includes a remote state backend configuration, a custom VPC network architecture, and an Elastic Container Registry (ECR) for Docker images.

---

## Project Structure

The project is organized using a modular approach to ensure reusability and maintainability:

```text
lesson-5/
│
├── main.tf                  # Root configuration to invoke and connect modules
├── backend.tf               # Remote state backend configuration (S3 + DynamoDB)
├── outputs.tf               # Global infrastructure outputs
│
├── modules/                 # Directory containing isolated infrastructure modules
│   │
│   ├── s3-backend/          # S3 Bucket & DynamoDB table for remote state
│   │   ├── s3.tf
│   │   ├── dynamodb.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── vpc/                 # Networking infrastructure (VPC, Subnets, IGW, NAT)
│   │   ├── vpc.tf
│   │   ├── routes.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── ecr/                 # Elastic Container Registry for Docker images
│       ├── ecr.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── README.md                # Project documentation
```

## Quick Start

1. Initialization and first run (without `backend.tf`):

```bash
# Initialize Terraform using a temporary local state file
terraform init

# Review the cloud changes about to take place
terraform plan

# Apply changes to build the S3 bucket, DynamoDB table, VPC, and ECR
terraform apply
```

2. Migrate State to Remote Backend (uncomment `backend.tf`):

```bash
# Re-initialize and migrate your state file up into the cloud backend
terraform init -migrate-state

# Verify changes and keep managing your pipeline safely via S3
terraform plan

# Apply future modifications directly using remote execution locks
terraform apply
```

3. Tearing Down Infrastructure:

```bash
# Clean up and completely remove all infrastructure resources
terraform destroy
```

## Module Overview

1. s3-backend

This module sets up centralized, secure state management for infrastructure.

- **S3 Bucket**: Securely stores the terraform.tfstate file. It features server-side encryption (AES256) and has versioning enabled to recover older states if needed.
- **DynamoDB Table**: Utilizes a primary key named LockID to handle state locking. This stops multiple developers from modifying the infrastructure concurrently, preventing state file corruption.
- **Encryption & Privacy**: Enforces server-side encryption (AES256) by default and completely restricts public access using an explicit aws_s3_bucket_public_access_block to ensure infrastructure state files never leak to the public internet.

2. vpc

This module creates a dedicated network topology isolated from other virtual networks.

- **VPC**: Deploys a base virtual network with custom CIDR blocks.
- **Subnets**: Sections off the network into 3 Public Subnets (assigned with public IPs on launch for internet-facing resources) and 3 - Private Subnets (for backend databases or internal workloads) across 3 distinct Availability Zones.
- **Gateways & Routes**: Deploys an Internet Gateway for public traffic and a NAT Gateway so private subnet resources can securely download updates without exposing themselves to the public web.

3. ecr

This module manages container image storage.

- **Elastic Container Registry**: Generates an AWS-hosted Docker repository.
- **Vulnerability Scanning**: Employs scan_on_push = true to automatically review software configurations inside your Docker containers as soon as they reach the registry.
- **Account-Locked Access Policy**: Dynamically fetches the active AWS Account ID using data "aws_caller_identity" and restricts container image Push and Pull capabilities strictly to the root account (arn:aws:iam::${account_id}:root). This protects repository from accidental global/public access.
- **Lifecycle Policy**: Enforces cost optimization rules by expiring older image tags automatically while retaining exactly the top 10 copies.