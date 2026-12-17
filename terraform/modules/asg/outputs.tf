output "asg_name" {
  value = aws_autoscaling_group.main.name
}

output "asg_arn" {
  value = aws_autoscaling_group.main.arn
}

output "scaling_policy_arn" {
  value = aws_autoscaling_policy.cpu.arn
}
