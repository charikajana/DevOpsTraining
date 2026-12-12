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
  description = "Display name of the Oracle Cloud Monitoring VM"
  type        = string
  default     = "springboot-monitoring-vm"
}

variable "existing_vcn_name" {
  description = "Existing VCN display name to reuse (avoids exceeding the 2-VCN Always Free limit)"
  type        = string
  default     = "springboot-app-vm-vcn"
}

variable "existing_subnet_name" {
  description = "Existing Subnet display name inside existing_vcn_name"
  type        = string
  default     = "springboot-app-vm-subnet"
}

variable "vm_shape" {
  description = "Always Free ARM shape (4 OCPUs / 24 GB RAM Always Free)"
  type        = string
  default     = "VM.Standard.A1.Flex"
}

variable "ocpus" {
  description = "Number of OCPUs for A1.Flex"
  type        = number
  default     = 1
}

variable "memory_in_gbs" {
  description = "RAM in GB for A1.Flex"
  type        = number
  default     = 2
}
