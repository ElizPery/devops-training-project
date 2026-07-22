data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "kubernetes_namespace" "jenkins" {
  metadata {
    name = "jenkins"
  }
}

resource "kubernetes_storage_class_v1" "ebs_sc" {
  metadata {
    name = "ebs-sc"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  storage_provisioner = "ebs.csi.aws.com"

  reclaim_policy      = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"

  parameters = {
    type = "gp3"
  }
}

resource "aws_iam_role" "jenkins_kaniko_role" {
  name = "${var.cluster_name}-jenkins-kaniko-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Federated = var.oidc_provider_arn
        },
        Action = "sts:AssumeRoleWithWebIdentity",
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:jenkins:jenkins-sa"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "jenkins_ecr_policy" {
  name = "${var.cluster_name}-jenkins-kaniko-ecr-policy"
  role = aws_iam_role.jenkins_kaniko_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "EcrAuthToken"
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Sid    = "EcrPushPull"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:DescribeRepositories"
        ]
        Resource = var.ecr_repository_arn
      }
    ]
  })
}

resource "kubernetes_service_account_v1" "jenkins_sa" {
  metadata {
    name      = "jenkins-sa"
    namespace = "jenkins"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.jenkins_kaniko_role.arn
    }
  }

  depends_on = [kubernetes_namespace.jenkins]
}

resource "kubernetes_secret" "jenkins_secrets" {
  metadata {
    name      = "jenkins-secrets"
    namespace = "jenkins"
  }

  data = {
    "github-pat"             = var.github_pat
    "jenkins-admin-password" = var.jenkins_admin_password
    "jenkins-admin-user"     = "admin"
  }
}

resource "helm_release" "jenkins" {
  name             = "jenkins"
  namespace        = kubernetes_namespace.jenkins.metadata[0].name
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  version          = "5.8.27"
  create_namespace = false

  timeout = 900

  cleanup_on_fail = true
  atomic          = true

  values = [
    file("${path.module}/values.yaml")
  ]

  set {
    name  = "controller.extraEnv[0].name"
    value = "AWS_ACCOUNT_ID"
  }
  set {
    name  = "controller.extraEnv[0].value"
    value = data.aws_caller_identity.current.account_id
  }

  set {
    name  = "controller.extraEnv[1].name"
    value = "AWS_REGION"
  }
  set {
    name  = "controller.extraEnv[1].value"
    value = data.aws_region.current.name
  }

  set {
    name  = "controller.extraEnv[2].name"
    value = "GIT_REPO_URL"
  }

  set {
    name  = "controller.extraEnv[2].value"
    value = var.git_repository_url
  }

  depends_on = [
    kubernetes_service_account_v1.jenkins_sa,
    kubernetes_secret.jenkins_secrets
  ]

}