output "app_public_ip" {
  description = "Public IPv4 address of your Oracle Cloud App VM (set as VM_HOST in GitHub Secrets)"
  value       = oci_core_instance.app_vm.public_ip
}

output "ssh_command" {
  description = "Run this command to SSH into your App VM"
  value       = "ssh ubuntu@${oci_core_instance.app_vm.public_ip}"
}

output "test_login_url" {
  description = "Test environment Login URL (after deploy-test runs)"
  value       = "http://${oci_core_instance.app_vm.public_ip}:8000/login"
}

output "prod_login_url" {
  description = "Prod environment Login URL (after deploy-prod runs)"
  value       = "http://${oci_core_instance.app_vm.public_ip}:8080/login"
}
