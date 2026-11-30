# ============================================================
# VPC OUTPUTS
# ============================================================

output "vpc_id" {
  value = aws_vpc.application.id
}

output "vpc_cidr" {
  value = aws_vpc.application.cidr_block
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "nat_gateway_id" {
  value = aws_nat_gateway.application.id
}

# ============================================================
# EKS OUTPUTS
# ============================================================

output "cluster_name" {
  value = aws_eks_cluster.application.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.application.endpoint
}

output "cluster_version" {
  value = aws_eks_cluster.application.version
}

output "cluster_security_group_id" {
  value = aws_eks_cluster.application.vpc_config[0].cluster_security_group_id
}

output "node_group_name" {
  value = aws_eks_node_group.application.node_group_name
}

output "cluster_oidc_issuer" {
  value = aws_eks_cluster.application.identity[0].oidc[0].issuer
}

output "ebs_csi_role_arn" {
  value = aws_iam_role.ebs_csi.arn
}
