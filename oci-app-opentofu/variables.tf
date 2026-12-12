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
  description = "Display name of the Oracle Cloud App VM"
  type        = string
  default     = "springboot-app-vm"
}

variable "vm_shape" {
  description = "Always Free shape: VM.Standard.E2.1.Micro (AMD) or VM.Standard.A1.Flex (ARM)"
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
