variable "compartment_ocid" {
  description = "Compartment OCID (or set TF_VAR_compartment_ocid globally)"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to your local SSH public key (.pub) to log into Ubuntu"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "instance_name" {
  description = "Display name of the Oracle Cloud DB VM"
  type        = string
  default     = "springboot-db-vm"
}

variable "vm_shape" {
  description = "Always Free shape: VM.Standard.E2.1.Micro (AMD, up to 2 VMs) or VM.Standard.A1.Flex (ARM, up to 4 OCPUs / 24 GB)"
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "ocpus" {
  description = "Number of OCPUs (ignored for E2.1.Micro; up to 4 Always Free for A1.Flex)"
  type        = number
  default     = 1
}

variable "memory_in_gbs" {
  description = "RAM in GB (ignored for E2.1.Micro; up to 24 Always Free for A1.Flex)"
  type        = number
  default     = 4
}

variable "db_name" {
  description = "PostgreSQL database name to create on first boot"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "PostgreSQL username to create on first boot"
  type        = string
  default     = "app"
}

variable "db_password" {
  description = "PostgreSQL password for db_user (override in terraform.tfvars)"
  type        = string
  sensitive   = true
  default     = "secret"
}

variable "allowed_postgres_cidr" {
  description = "CIDR allowed to connect to PostgreSQL port 5432 (use <APP_VM_IP>/32 in production)"
  type        = string
  default     = "0.0.0.0/0"
}
