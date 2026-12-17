output "bucket_id" {
  description = "Centralized logging bucket ID"
  value       = aws_s3_bucket.logs.id

  depends_on = [
    aws_s3_bucket_policy.logs,
    aws_s3_bucket_server_side_encryption_configuration.logs
  ]
}

output "bucket_arn" {
  value = aws_s3_bucket.logs.arn
}

output "vpc_flow_log_id" {
  value = aws_flow_log.main.id
}
