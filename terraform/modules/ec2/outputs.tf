output "launch_template_id" {
  value = aws_launch_template.main.id
}

output "launch_template_version" {
  value = aws_launch_template.main.latest_version
}
