output "address" {
  description = "Hostname of the RDS instance."
  value       = aws_db_instance.default.address
}

output "port" {
  description = "Port the database listens on."
  value       = aws_db_instance.default.port
}
