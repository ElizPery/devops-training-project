# IAM role for EC2 nodes (Worker Nodes)
resource "aws_iam_role" "nodes" {
  # Role name for nodes
  name = "${var.cluster_name}-eks-nodes"

  # Policies allowing EC2 to add to the role
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
POLICY
}

# Policy binding for EKS Worker Nodes
resource "aws_iam_role_policy_attachment" "amazon_eks_worker_node_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.nodes.name
}

# Binding policy for Amazon VPC CNI plugin
resource "aws_iam_role_policy_attachment" "amazon_eks_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.nodes.name
}

# Policy jerk to read with Amazon ECR
resource "aws_iam_role_policy_attachment" "amazon_ec2_container_registry_read_only" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.nodes.name
}

# Creation of Node Group for EKS
resource "aws_eks_node_group" "general" {
  # EKS-cluster name
  cluster_name = aws_eks_cluster.eks.name
  
  # Node group name
  node_group_name = "general"
  
  # IAM role for nodes
  node_role_arn = aws_iam_role.nodes.arn

  # Subnetworks where EC2 nodes will be
  subnet_ids = var.subnet_ids

  # Type of EC2 installations for nodes
  capacity_type  = "ON_DEMAND"
  instance_types = ["${var.instance_type}"]

  # Scaling Configuration
  scaling_config {
    desired_size = var.desired_size  
    max_size     = var.max_size      
    min_size     = var.min_size      
  }

  # Node update configuration
  update_config {
    max_unavailable = 1  # The maximum number of nodes that can be updated simultaneously
  }

  # Adds labels to nodes
  labels = {
    role = "general"  # Tag "role" with the value "general"
  }

  # Dependencies for creating Node Group
  depends_on = [
    aws_iam_role_policy_attachment.amazon_eks_worker_node_policy,
    aws_iam_role_policy_attachment.amazon_eks_cni_policy,
    aws_iam_role_policy_attachment.amazon_ec2_container_registry_read_only,
  ]

  # Ignores changes to desired_size to avoid conflicts
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

