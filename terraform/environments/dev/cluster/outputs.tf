output "automation_instance_id" {
  description = "EC2 instance ID of the BlogApp dev automation host"
  value       = module.automation.id
}

output "control_plane_instance_id" {
  description = "EC2 instance ID of the BlogApp dev Kubernetes control plane"
  value       = module.control_plane.id
}

output "worker_autoscaling_groups" {
  description = "Worker ASG names and launch configuration by availability zone"

  value = {
    for az, pool in module.workers : az => {
      name               = pool.autoscaling_group_name
      arn                = pool.autoscaling_group_arn
      launch_template_id = pool.launch_template_id
      subnet_id          = local.foundation.subnets_by_az[az].private_subnet_id
      min_size           = var.worker_min_size_by_az[az]
      max_size           = 2
    }
  }
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role ARN for the dev Kubernetes Cluster Autoscaler"
  value       = aws_iam_role.cluster_autoscaler.arn
}