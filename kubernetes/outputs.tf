output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.example.name
}

output "cluster_endpoint" {
  description = "Endpoint of the Kubernetes API server."
  value       = aws_eks_cluster.example.endpoint
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.example.arn
}

output "cluster_role_arn" {
  description = "ARN of the IAM role used by the cluster."
  value       = aws_iam_role.example.arn
}
