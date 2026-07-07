terraform {
  required_version = ">= 1.2"
  required_providers {
     aws = {
       source  = "hashicorp/aws"
       version = "~> 5.92"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

# Connecting the S3 and DynamoDB modules
module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = "terraform-state-bucket-elizabeth"
  table_name  = "terraform-locks"
}

# Connecting the VPC module
module "vpc" {
  source             = "./modules/vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]
  vpc_name           = "lesson-5-vpc"
}

# Connecting the ECR module
module "ecr" {
  source      = "./modules/ecr"
  ecr_name    = "lesson-5-ecr"
  scan_on_push = true
}

module "eks" {
  source          = "./modules/eks"          
  cluster_name    = "eks-cluster-demo"            
  subnet_ids      = module.vpc.public_subnets     
  instance_type   = "t3.small"                    
  desired_size    = 1                             
  max_size        = 2                             
  min_size        = 1                             
}