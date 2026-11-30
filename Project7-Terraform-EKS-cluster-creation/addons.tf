# ============================================================
# EKS OIDC PROVIDER
# ==========================================================

data "tls_certificate" "eks" {
  url = aws_eks_cluster.application.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  url = aws_eks_cluster.application.identity[0].oidc[0].issuer

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    data.tls_certificate.eks.certificates[0].sha1_fingerprint
  ]
}

# ============================================================
# EBS CSI DRIVER IAM ROLE
# ============================================================

resource "aws_iam_role" "ebs_csi" {
  name = "${var.cluster_name}-ebs-csi-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Federated = aws_iam_openid_connect_provider.eks.arn
      }

      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "${replace(
            aws_iam_openid_connect_provider.eks.url,
            "https://",
            ""
          )}:aud" = "sts.amazonaws.com"

          "${replace(
            aws_iam_openid_connect_provider.eks.url,
            "https://",
            ""
          )}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ebs_csi_policy" {
  role = aws_iam_role.ebs_csi.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

# ============================================================
# VPC CNI ADD-ON
# ============================================================

resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.application.name
  addon_name   = "vpc-cni"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [
    aws_eks_node_group.application
  ]
}

# ============================================================
# COREDNS ADD-ON
# ============================================================

resource "aws_eks_addon" "coredns" {
  cluster_name = aws_eks_cluster.application.name
  addon_name   = "coredns"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [
    aws_eks_node_group.application
  ]
}

# ============================================================
# KUBE PROXY ADD-ON
# ============================================================

resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.application.name
  addon_name   = "kube-proxy"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [
    aws_eks_cluster.application
  ]
}

# ============================================================
# EBS CSI DRIVER ADD-ON
# ============================================================

resource "aws_eks_addon" "ebs_csi" {
  cluster_name = aws_eks_cluster.application.name
  addon_name   = "aws-ebs-csi-driver"

  service_account_role_arn = aws_iam_role.ebs_csi.arn

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [
    aws_eks_node_group.application,
    aws_iam_role_policy_attachment.ebs_csi_policy
  ]
}
