# Final Project: End-to-End GitOps CI/CD Pipeline with Jenkins, Argo CD and Terraform on AWS

This project demonstrates how to provision a production-ready Kubernetes infrastructure on AWS using Terraform and deploy a containerized Django web application utilizing an automated GitOps CI/CD workflow. It seamlessly bridges Jenkins (acting as the CI build engine via dynamic Kubernetes agents and Kaniko) and Argo CD (acting as the CD GitOps controller implementing automated self-healing deployments), alongside an integrated observability and monitoring stack powered by Prometheus and Grafana.

The infrastructure features a custom VPC network architecture, an Elastic Container Registry (ECR), an Elastic Kubernetes Service (EKS) cluster with OpenID Connect (OIDC), AWS EBS CSI Driver integration for stateful applications, and a declarative App-of-Apps deployment strategy.

---

## Project Structure

The project is organized using a modular approach to ensure reusability, maintainability and complete automation:

```text
lesson-db-module/
│
├── main.tf                  # Root configuration to invoke and connect modules
├── backend.tf               # Remote state backend configuration (S3 + DynamoDB)
├── variables.tf             # Global variables declaration
├── terraform.tfvars         # Environment-specific values (credentials, config overrides)
├── outputs.tf               # Global infrastructure outputs
│
├── modules/                 # Directory containing isolated infrastructure modules
│   ├── s3-backend/          # S3 Bucket & DynamoDB table for remote state
│   │   ├── s3.tf
│   │   ├── dynamodb.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── vpc/                 # Networking infrastructure (VPC, Subnets, IGW, Routes)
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
│   ├── rds/                 # Universal Database Module (RDS / Aurora)
│   │   ├── rds.tf           # Standalone RDS instance resources
│   │   ├── aurora.tf        # High-availability Aurora Cluster resources
│   │   ├── shared.tf        # Common Security Groups, Subnet Groups, and Parameter Groups
│   │   ├── variables.tf     # Strict variable typing, descriptions, and defaults
│   │   └── outputs.tf       # Standardized db_endpoint abstraction
│   │
│   ├── eks/                 # Amazon EKS Cluster and Worker Node Groups
│   │   ├── eks.tf           # Cluster Control Plane & Access Entries
│   │   ├── aws_ebs_csi_driver.tf # EBS CSI Driver integration with AWS OIDC/IRSA
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── monitoring/          # Kubernetes Monitoring Module (Helm-managed)
│   │   ├── monitoring.tf    # Helm releases for Prometheus & Grafana
│   │   ├── variables.tf     # Chart versions, credentials, and namespace options
│   │   ├── providers.tf     # Explicit K8s and Helm provider requirements
│   │   └── outputs.tf       # Namespace tracking and service commands
│   │
│   ├── jenkins/             # GitOps CI Engine Module (Helm-managed)
│   │   ├── jenkins.tf       # Helm release, ServiceAccounts, and K8s RBAC
│   │   ├── variables.tf     # Cluster input mappings
│   │   ├── providers.tf     # K8s & Helm cluster access definitions
│   │   ├── values.yaml      # Configuration-as-Code (JCasC) & Seed Job configs
│   │   └── outputs.tf       # Dynamic service connectivity tracking
│   │ 
│   └── argo_cd/             # GitOps CD Engine Module (Helm-managed)
│       ├── argo_cd.tf       # Core Argo CD Helm release and App-of-Apps bootstrapper
│       ├── variables.tf     # Chart tags and namespace overrides
│       ├── providers.tf     # Cluster provider endpoints
│       ├── values.yaml      # UI exposure and service access properties
│       ├── outputs.tf       # Dynamic credential commands and endpoint mappings
│       │
│       └── charts/          # Internal App-of-Apps bootstrapping chart
│           ├── Chart.yaml
│           ├── values.yaml  # Default targets and target branch declarations
│           └── templates/
│               ├── application.yaml # Declarative Argo Application CRD
│               └── repository.yaml  # Autowired Git credentials secret
│
├── charts/                  # Infrastructure configurations tracked by Argo CD
│   └── django-app/          # Helm Chart for the Django Web Application
│       ├── templates/       # Kubernetes manifest templates
│       │   ├── deployment.yaml
│       │   ├── service.yaml
│       │   ├── configmap.yaml
│       │   └── hpa.yaml
│       ├── Chart.yaml
│       └── values.yaml      # ConfigMap variables and tracked image tags (modified by Jenkins)
│
├── Jenkinsfile              # Declarative multi-stage pipeline using Kaniko & Git agents
└── docker/django/Dockerfile # Production multi-stage Docker build config for Django
└── README.md                # Project documentation
```

## CI/CD & Infrastructure Architecture

```mermaid
graph TD
    %% Nodes definition
    User([Developer / Admin])
    GitRepo[(GitHub Repo)]
    
    subgraph EKS_Cluster ["AWS EKS Cluster"]
        subgraph Jenkins_NS ["Namespace: jenkins"]
            JenkinsController["Jenkins Controller (JCasC)"]
            KanikoPod["Kaniko Agent Pod"]
            IRSA["IRSA ServiceAccount"]
        end
        
        subgraph App_NS ["Namespace: default / django-app"]
            DjangoApp["Django Workload (Gunicorn)"]
            PostgresDB[("PostgreSQL DB")]
        end

        subgraph Monitoring_NS ["Namespace: monitoring"]
            Prometheus["Prometheus Engine"]
            Grafana["Grafana Dashboards"]
        end
        
        subgraph Argo_NS ["Namespace: argocd"]
            ArgoCD["Argo CD Controller"]
        end
      
    end
    
    ECR[("AWS ECR Registry")]

    %% Flow connections
    User -->|1. Git Push| GitRepo
    JenkinsController -->|2. Triggers Pipeline| KanikoPod
    KanikoPod -->|3. Uses IRSA to Auth| IRSA
    KanikoPod -->|4. Build & Push Image| ECR
    KanikoPod -->|5. Update Helm Tag & Push| GitRepo
    
    ArgoCD -->|6. Syncs Manifests / Helm| GitRepo
    ArgoCD -->|7. Deploys / Updates| DjangoApp
    DjangoApp -->|8. Connects| PostgresDB
    Prometheus -.->|9. Scrapes Metrics| DjangoApp
    Grafana -.->|10. Visualizes Data| Prometheus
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

# Build out the complete VPC, EKS, ECR, Jenkins, and Argo CD topology
terraform apply -auto-approve
 
```
3. Configure Local Kubernetes Context (kubectl):

Once the EKS cluster status transitions to ACTIVE, link local kubectl client to the new cluster:

```bash
aws eks update-kubeconfig --region us-west-2 --name eks-cluster-demo
```

## Application Deployment Pipeline

The end-to-end delivery pipeline operates 100% hands-free using GitOps best practices:

1. The Continuous Integration (CI) Stage — Jenkins:

When a developer pushes code modifications into the Application Repository:

1.1 Jenkins registers the change webhook and schedules the orchestrator.
1.2 A dynamic agent Pod spins up in EKS containing an isolated Kaniko container.
1.3 Kaniko securely builds the production Dockerfile inside user-space and uses its AWS IAM-linked role (IRSA) to authenticatingly push the image layers to Amazon ECR.
1.4 The Git agent stage updates the target application release property tag directly inside the GitOps file (charts/django-app/values.yaml) and commits it back to the main branch.

2. The Continuous Delivery (CD) Stage — Argo CD:

As soon as the new image tag is detected in the Git repository:

2.1 The Argo CD Application Controller parses the update.
2.2 Argo CD automatically recalculates cluster targets, flags the existing cluster resources as OutOfSync, and triggers a non-disruptive, zero-downtime rolling update.
2.3 The cluster workloads match the explicit target definitions in Git without running any local kubectl scripts.

## Security & Database Configuration (Helm)

For security reasons, the default PostgreSQL database password in `values.yaml` is set to `CHANGEME`.

> ⚠️ **Important:** Do not use the default password in a live environment! Always override it during deployment.

### Overriding the PostgreSQL Password

You can set a secure password using one of two methods:

#### Option 1: Via the `--set` Flag (CLI)
Pass the password directly when installing or upgrading the Helm release:

```bash
helm upgrade --install django-app ./charts/django-app \
  --set secret.postgresPassword="YourStrongPassword123!"
```

#### Option 2: Via a Custom Secrets File (Recommended)
Create a local file named `values-secret.yaml` (ensure this file is listed in `.gitignore`):

```yaml
secret:
  postgresPassword: "YourStrongPassword123!"
```

Deploy the chart passing both values files:

```bash
helm upgrade --install django-app ./charts/django-app \
  -f charts/django-app/values.yaml \
  -f values-secret.yaml
```

## Infrastructure & Deployment Verification

1. Verify Jenkins Connectivity

Access your automatically configured Jenkins dashboard to track pipeline execution

```bash
# Getting an automatically generated Jenkins admin password
kubectl get secret --namespace jenkins jenkins-secrets -o jsonpath="{.data.jenkins-admin-password}" | base64 --decode

# Port-forward the internal controller service to your local machine
kubectl port-forward svc/jenkins 8080:80 -n jenkins
```

Navigate to http://localhost:8080. Your Jenkins instance comes pre-configured via JCasC with the required GitHub API keys and your operational infrastructure pipeline seed job!

2. Verify Argo CD Synchronizations

Audit live application statuses via the Argo CD Web UI:

```bash
# Retrieve the auto-generated administrative decryption password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Get the public LoadBalancer URL assigned by AWS (if type: LoadBalancer is used)
kubectl get svc -n argocd argo-cd-argocd-server -o jsonpath="{.status.loadBalancer.ingress[0].hostname}"

# ALTERNATIVE: Port-forward the console if it is deployed without a public LoadBalancer
kubectl port-forward -n argocd svc/argo-cd-argocd-server 8081:443
```

Navigate to the printed https://AWS-ELB-URL address (or https://localhost:8081 if using port-forward) in your browser and log in as `admin`.

3. Verify Monitoring & Grafana Dashboards

Verify that Prometheus and Grafana are operational in the `monitoring` namespace:

```bash
# Check running pods in the monitoring namespace
kubectl get pods -n monitoring

# Port-forward the Grafana web application
kubectl port-forward -n monitoring svc/grafana 3000:80
```

Navigate to http://localhost:3000 in your browser (username: `admin`, password: value configured via grafana_admin_password (default: admin123)). 

4. Inspect Live Cluster State

Ensure all application and system pods are running optimally across the cluster:

```bash
# Check worker node statuses and EBS CSI driver volumes attachment
kubectl get nodes

# Monitor production pods in the target namespace
kubectl get pods -n prod

# Trace LoadBalancer entrypoint routing configurations
kubectl get svc -n prod
```

```bash
kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
```


## Tearing Down Infrastructure:

```bash
# 1. Clean up and destroy all primary cluster infrastructure via root Terraform
terraform destroy -auto-approve

# 2. Navigate to the state management module directory
cd modules/s3-backend

# 3. Destroy backend storage pools and lock-tracking tables completely
terraform destroy -auto-approve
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

4. eks & aws_ebs_csi_driver

- **Control Plane**: Deploys a managed Kubernetes master plane with endpoint public and private access enabled for direct kubectl integrations.
- **Authentication & Security**: Utilizes EKS Access Entries (authentication_mode = "API") to bind administrative role policies directly to the deploying IAM principal securely.
- **Managed Worker Node Groups**: Deploys AWS EC2 instances running EKS-optimized Linux AMIs. Nodes are sized as t3.small to ensure the core Kubernetes networking system pods have sufficient memory to run without failing.
- **AWS EBS CSI Driver**: Automatically mounts persistent block store drives (gp3) to cluster worker nodes using an IRSA-linked role (ebs-csi-controller-sa). This keeps Jenkins pipelines and historical data intact across Pod restarts.

5. jenkins

- **Dynamic Agents**: Avoids fixed build nodes by spawning temporary worker Pods on demand using the Kubernetes plugin.
- **JCasC Automation**: Boots up pre-configured with secure credentials and an automated seed-job. The seed job automatically builds and registers target application pipelines from Git code repositories.

6. argo_cd

- **App-of-Apps Pattern**: Instead of managing individual application charts through Terraform, a root Helm chart (argo_apps) bootstraps other deployment targets inside the cluster.
- **Application CRD**: Monitors the charts/django-app/ pathway on the target repository. It automatically reconciles configuration drift (selfHeal = true) and auto-deletes orphaned cloud objects (prune = true).

7. monitoring

A declarative, Helm-driven Kubernetes monitoring module deployed into a dedicated `monitoring` namespace.

- **Prometheus Engine**: IDeploys a Prometheus server via Helm to collect, aggregate, and store real-time operational metrics across node instances and application containers.
- **Grafana Dashboard Engine**: Automated deployment of Grafana web UI populated with customizable visualization panels. Configured with declarative user authentication managed securely via Terraform variables (`grafana_admin_password`).

8. rds (Flexible Database Module)

A production-ready, highly reusable database module that conditionally abstracts the provisioning of either a standalone AWS RDS instance or a multi-node AWS Aurora Cluster based on a single Boolean flag.

- **Conditional Logic Topology**: Uses advanced count interpolation to isolate environment requirements. Setting use_aurora = true dynamically spins up an Elastic Aurora storage engine cluster combined with functional operational processing compute instances. Setting use_aurora = false gracefully provisions a cost-optimized standalone aws_db_instance.
- **Shared Network & Security Baselines**: Automatically maps underlying subnets via an aws_db_subnet_group restricted to isolated private VPC segments. An independent aws_security_group isolates database ports (e.g., 5432 for PostgreSQL), opening ingress capabilities exclusively to resources residing within the internal vpc_cidr boundaries (such as EKS node groups).
- **Declarative Performance Parameters**: Provisions custom performance configuration templates (aws_db_parameter_group or aws_rds_cluster_parameter_group depending on the selected architecture type). These groups enforce key operational settings out of the box:
-- max_connections = 200 (Optimizes connection pools for simultaneous container connections)

## Universal RDS / Aurora Database Module

This project includes a flexible Terraform module located at `./modules/rds` that provisions either a standalone AWS RDS instance or a high-availability AWS Aurora Cluster based on a single boolean flag (`use_aurora`).

### Usage Examples

#### 1. Provisioning Standalone PostgreSQL (RDS)
```hcl
module "rds" {
  source = "./modules/rds"

  name               = "myapp-db"
  use_aurora         = false
  engine             = "postgres"
  engine_version     = "15.13"
  instance_class     = "db.t3.small"
  allocated_storage  = 20
  db_name            = "myapp"
  username           = "postgres"
  password           = "YourStrongPassword123!"
  vpc_id             = module.vpc.vpc_id
  subnet_private_ids = module.vpc.private_subnets
  subnet_public_ids  = module.vpc.public_subnets

  parameters = {
    max_connections = "200"
    log_statement   = "all"
    work_mem        = "4096"
  }
}
```

#### 2. Provisioning Aurora PostgreSQL Cluster

To switch from standalone RDS to Aurora, simply set `use_aurora = true`

```hcl
module "rds" {
  source = "./modules/rds"

  name                  = "myapp-aurora"
  use_aurora            = true
  aurora_replica_count = 2
  engine_cluster        = "aurora-postgresql"
  engine_version_cluster= "15.13"
  instance_class        = "db.t3.small"
  db_name               = "myapp"
  username              = "postgres"
  password              = "YourStrongPassword123!"
  vpc_id                = module.vpc.vpc_id
  subnet_private_ids    = module.vpc.private_subnets
  subnet_public_ids     = module.vpc.public_subnets
}
```

### Module Input Variables

| Variable | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `name` | `string` | *Required* | Name identifier for the database instance or cluster. |
| `db_name` | `string` | *Required* | Name of the initial database to create. |
| `db_port` | `number` | `5432`| Name of the initial database to create. |
| `username` | `string` | *Required* | Master database administrator username. |
| `password` | `string` | *Required* | Master database administrator password (**Sensitive**). |
| `vpc_id` | `string` | *Required* | Target VPC ID where the Security Group will be deployed. |
| `subnet_private_ids` | `list(string)` | *Required* | List of private subnet IDs used for the DB Subnet Group. |
| `subnet_public_ids` | `list(string)` | *Required* | List of public subnet IDs used when public access is enabled. |
| `use_aurora` | `bool` | `false` | Set `true` to provision an Aurora Cluster, or `false` for standalone RDS. |
| `engine` | `string` | `"postgres"` | Database engine type for standalone RDS. |
| `engine_version` | `string` | `"15.13"` | Engine version for standalone RDS. |
| `engine_cluster` | `string` | `"aurora-postgresql"` | Database engine type for Aurora cluster. |
| `engine_version_cluster` | `string` | `"15.13"` | Engine version for Aurora cluster. |
| `parameter_group_family_rds` | `string` | `"postgres15"` | DB parameter group family for standalone RDS. |
| `parameter_group_family_aurora` | `string` | `"aurora-postgresql15"` | DB cluster parameter group family for Aurora. |
| `instance_class` | `string` | `"db.t3.micro"` | Compute instance class for DB nodes. |
| `allocated_storage` | `number` | `20` | Storage capacity allocated in GB (standalone RDS only). |
| `aurora_replica_count` | `number` | `1` | Number of reader replica instances for Aurora cluster. |
| `publicly_accessible` | `bool` | `false` | Controls whether database endpoints are publicly accessible. |
| `multi_az` | `bool` | `false` | Enables Multi-AZ deployment for standalone RDS instance high availability. |
| `parameters` | `map(string)` | `{"max_connections":"200", "log_statement":"all", "work_mem":"4096"}` | Key-value map of parameter group settings. |
| `backup_retention_period` | `number` | `1` | Retention window in days for automated database backups. |
| `tags` | `map(string)` | `{}` | Key-value map of resource tags to assign to all components. |

### How to Switch Database Engine & Configurations

#### 1. Switch Engine (e.g., PostgreSQL to MySQL):

- Set `engine = "mysql"` and `engine_version = "8.0"` (for RDS).
- Update `parameter_group_family_rds = "mysql8.0"`.

#### 2. Scale DB Performance::

- Change `instance_class` (e.g., from `db.t3.small` to `db.r6g.xlarge`).