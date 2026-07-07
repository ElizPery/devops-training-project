# Lesson 7: Kubernetes Deployment with Helm on AWS (EKS & ECR)

This project demonstrates how to provision a production-ready Kubernetes infrastructure on AWS using Terraform and deploy a containerized Django web application utilizing Helm. It includes a custom VPC network architecture, an Elastic Container Registry (ECR) for hosting Docker images, an Elastic Kubernetes Service (EKS) cluster, and a full Helm chart configuration featuring Horizontal Pod Autoscaling (HPA) and centralized configuration management via ConfigMaps.

---

## Project Structure

The project is organized using a modular approach to ensure reusability and maintainability:

```text
lesson-7/
│
├── main.tf                  # Root configuration to invoke and connect modules
├── backend.tf               # Remote state backend configuration (S3 + DynamoDB)
├── outputs.tf               # Global infrastructure outputs
│
├── modules/                 # Directory containing isolated infrastructure modules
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
│   ├── ecr/                 # Elastic Container Registry for Docker images
│   │   ├── ecr.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── eks/                 # Amazon EKS Cluster and Worker Node Groups
│       ├── eks.tf           # Cluster Control Plane & Access Entries
│       ├── node.tf          # Managed Node Groups (t3.small worker nodes)
│       ├── variables.tf
│       └── outputs.tf
│
├── charts/                  # Kubernetes Helm Charts directory
│   └── django-app/          # Custom Helm Chart for the Django Web Application
│       ├── templates/       # Kubernetes manifest templates
│       │   ├── deployment.yaml
│       │   ├── service.yaml
│       │   ├── configmap.yaml
│       │   └── hpa.yaml
│       ├── Chart.yaml       # Chart definition metadata
│       └── values.yaml      # Application configuration and environment variables
│
└── README.md                # Project documentation
```

## Infrastructure Quick Start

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
3. Configure Local Kubernetes Context (kubectl):

Once the EKS cluster status transitions to ACTIVE, link local kubectl client to the new cluster:

```bash
aws eks update-kubeconfig --region us-west-2 --name eks-cluster-demo
```

## Application Deployment Pipeline

1. Build and Push Django Docker Image to ECR:

Before deploying via Helm, authenticate your local Docker daemon with AWS ECR, tag the Django application image from branch lesson-4 and push it to the registry:

```bash
# Authenticate Docker to your AWS ECR Registry (Replace 851721232702 with your Account ID)
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 851721232702.dkr.ecr.us-west-2.amazonaws.com

# Tag your existing local Django image to match the remote repository target
docker tag django-app:latest [851721232702.dkr.ecr.us-west-2.amazonaws.com/django-app:latest](https://851721232702.dkr.ecr.us-west-2.amazonaws.com/django-app:latest)

# Push the container image layers up to AWS ECR
docker push [851721232702.dkr.ecr.us-west-2.amazonaws.com/django-app:latest](https://851721232702.dkr.ecr.us-west-2.amazonaws.com/django-app:latest)
```

2. Deploy the Application using Helm:

Navigate to the root directory and install your custom Helm chart into the Kubernetes cluster:

```bash
# Install the Django application chart
helm install production-django ./charts/django-app
```

## Infrastructure & Deployment Verification

Ensure that all components are running optimally inside the cluster:

```bash
# Check the operational status of your worker node instances
kubectl get nodes

# Monitor the running application Pods
kubectl get pods

# View the ConfigMap holding the application environment variables
kubectl get configmap

# View the Horizontal Pod Autoscaler status and CPU utilization tracking
kubectl get hpa

# Locate the LoadBalancer public address assigned to your application
kubectl get svc
```

## Tearing Down Infrastructure:

```bash
# Uninstall the application Helm deployment
helm uninstall production-django

# Clean up and destroy all AWS infrastructure via Terraform
terraform destroy
```

## Module & Component Architecture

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

4. eks

- **Control Plane**: Deploys a managed Kubernetes master plane with endpoint public and private access enabled for direct kubectl integrations.
- **Authentication & Security**: Utilizes EKS Access Entries (authentication_mode = "API") to bind administrative role policies directly to the deploying IAM principal securely.
- **Managed Worker Node Groups**: Deploys AWS EC2 instances running EKS-optimized Linux AMIs. Nodes are sized as t3.small to ensure the core Kubernetes networking system pods have sufficient memory to run without failing.

5. charts/django-app

- **Deployment**: Configures exactly how the Django containers execute. Features specific CPU and Memory resource request boundaries so cluster schedulers can calculate resource metrics effectively.
- **Service**: Spines up an external-facing cloud LoadBalancer. It maps external HTTP port 80 requests directly down into internal Django container workloads listening on port 8000.
- **ConfigMap**: Dynamically decouples configuration from code by generating environment variables directly out of values.yaml maps and injection via envFrom into the pods.
- **Horizontal Pod Autoscaler (HPA)**: Implements automated elasticity. It continuously tracks target resource metrics, horizontally scaling container replica instances from a baseline minimum of 2 up to a maximum of 6 pods whenever collective CPU usage exceeds 70%.