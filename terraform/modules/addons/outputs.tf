output "pod_identity_agent_addon_arn" {
  description = "EKS Pod Identity Agent add-on ARN"
  value       = aws_eks_addon.pod_identity_agent.arn
}

output "vpc_cni_addon_arn" {
  description = "VPC CNI add-on ARN"
  value       = aws_eks_addon.vpc_cni.arn
}

output "coredns_addon_arn" {
  description = "CoreDNS add-on ARN"
  value       = aws_eks_addon.coredns.arn
}

output "kube_proxy_addon_arn" {
  description = "Kube-proxy add-on ARN"
  value       = aws_eks_addon.kube_proxy.arn
}

output "ebs_csi_addon_arn" {
  description = "EBS CSI driver add-on ARN"
  value       = aws_eks_addon.ebs_csi.arn
}
