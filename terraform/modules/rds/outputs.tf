output "db_instance_id" {
  value = aws_db_instance.main.identifier
}

output "db_instance_arn" {
  value = aws_db_instance.main.arn
}

output "db_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "db_address" {
  value = aws_db_instance.main.address
}

output "db_port" {
  value = aws_db_instance.main.port
}

output "database_name" {
  value = aws_db_instance.main.db_name
}

output "master_secret_arn" {
  value = aws_db_instance.main.master_user_secret[0].secret_arn
}
