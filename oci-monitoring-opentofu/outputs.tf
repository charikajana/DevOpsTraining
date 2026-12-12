output "monitoring_public_ip" {
  description = "Public IPv4 address of your Oracle Cloud Monitoring VM"
  value       = oci_core_instance.monitoring_vm.public_ip
}

output "uptime_kuma_url" {
  description = "Open this URL in your browser to configure Uptime Kuma"
  value       = "http://${oci_core_instance.monitoring_vm.public_ip}:3001"
}

output "ssh_command" {
  description = "Run this command to SSH into your Monitoring VM"
  value       = "ssh ubuntu@${oci_core_instance.monitoring_vm.public_ip}"
}
