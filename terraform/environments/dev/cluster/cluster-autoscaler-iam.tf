locals {
  cluster_autoscaler_oidc_host = trimprefix(
    local.foundation.oidc_issuer_url,
    "https://"
  )
}

data "aws_iam_openid_connect_provider" "cluster_autoscaler" {
  url = local.foundation.oidc_issuer_url
}

data "aws_iam_policy_document" "cluster_autoscaler_assume_role" {
  statement {
    sid     = "AllowClusterAutoscalerServiceAccount"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      identifiers = [
        data.aws_iam_openid_connect_provider.cluster_autoscaler.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.cluster_autoscaler_oidc_host}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.cluster_autoscaler_oidc_host}:sub"

      values = [
        "system:serviceaccount:kube-system:cluster-autoscaler"
      ]
    }
  }
}

resource "aws_iam_role" "cluster_autoscaler" {
  name        = "blogapp-dev-cluster-autoscaler"
  description = "IAM role for Kubernetes Cluster Autoscaler in BlogApp dev"

  assume_role_policy = data.aws_iam_policy_document.cluster_autoscaler_assume_role.json
}

data "aws_iam_policy_document" "cluster_autoscaler_permissions" {
  statement {
    sid    = "ReadAutoScalingAndEC2Metadata"
    effect = "Allow"

    actions = [
      "autoscaling:DescribeAutoScalingGroups",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeLaunchConfigurations",
      "autoscaling:DescribeScalingActivities",
      "autoscaling:DescribeTags",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeLaunchTemplateVersions",
      "ec2:GetInstanceTypesFromInstanceRequirements",
    ]

    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.aws_region]
    }
  }

  statement {
    sid    = "ScaleOnlyBlogAppDevWorkerGroups"
    effect = "Allow"

    actions = [
      "autoscaling:SetDesiredCapacity",
      "autoscaling:TerminateInstanceInAutoScalingGroup",
    ]

    resources = [
      for pool in module.workers :
      pool.autoscaling_group_arn
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/k8s.io/cluster-autoscaler/enabled"
      values   = ["true"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/k8s.io/cluster-autoscaler/blogapp-dev"
      values   = ["owned"]
    }
  }
}

resource "aws_iam_role_policy" "cluster_autoscaler" {
  name   = "blogapp-dev-cluster-autoscaler"
  role   = aws_iam_role.cluster_autoscaler.name
  policy = data.aws_iam_policy_document.cluster_autoscaler_permissions.json
}