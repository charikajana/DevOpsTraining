output "db_public_ip" {
  description = "Public IPv4 address of your Oracle Cloud DB VM"
  value       = oci_core_instance.db_vm.public_ip
}

output "db_private_ip" {
  description = "Private IPv4 address of your Oracle Cloud DB VM"
  value       = oci_core_instance.db_vm.private_ip
}

output "ssh_command" {
  description = "Run this command to SSH into your DB VM"
  value       = "ssh ubuntu@${oci_core_instance.db_vm.public_ip}"
}

output "spring_datasource_url" {
  description = "JDBC URL for your Spring Boot App VM"
  value       = "jdbc:postgresql://${oci_core_instance.db_vm.public_ip}:5432/${var.db_name}"
}

output "uptime_kuma_url" {
  description = "Uptime Kuma monitoring UI URL"
  value       = "http://${oci_core_instance.db_vm.public_ip}:3001"
}
