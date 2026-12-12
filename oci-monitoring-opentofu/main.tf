# 1. Discover Availability Domain
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_ocid
}

# 2. Discover Latest Canonical Ubuntu 24.04 Image matching VM.Standard.A1.Flex (ARM64)
data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.vm_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# 3. Reuse Existing App VCN & Subnet (stays within 2-VCN Always Free quota)
data "oci_core_vcns" "existing" {
  compartment_id = var.compartment_ocid
  display_name   = var.existing_vcn_name
}

data "oci_core_subnets" "existing" {
  compartment_id = var.compartment_ocid
  vcn_id         = data.oci_core_vcns.existing.virtual_networks[0].id
  display_name   = var.existing_subnet_name
}

# 4. Dedicated Network Security Group (opens port 3001 for Uptime Kuma + port 22 SSH)
resource "oci_core_network_security_group" "monitoring_nsg" {
  compartment_id = var.compartment_ocid
  vcn_id         = data.oci_core_vcns.existing.virtual_networks[0].id
  display_name   = "${var.instance_name}-nsg"
}

resource "oci_core_network_security_group_security_rule" "egress_all" {
  network_security_group_id = oci_core_network_security_group.monitoring_nsg.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "ingress_ssh" {
  network_security_group_id = oci_core_network_security_group.monitoring_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "0.0.0.0/0"
  source_type               = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

resource "oci_core_network_security_group_security_rule" "ingress_uptime_kuma" {
  network_security_group_id = oci_core_network_security_group.monitoring_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "0.0.0.0/0"
  source_type               = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 3001
      max = 3001
    }
  }
}

# 5. Always Free ARM Monitoring VM + Auto-Install Docker & Uptime Kuma
resource "oci_core_instance" "monitoring_vm" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_ocid
  display_name        = var.instance_name
  shape               = var.vm_shape

  dynamic "shape_config" {
    for_each = var.vm_shape == "VM.Standard.A1.Flex" ? [1] : []
    content {
      ocpus         = var.ocpus
      memory_in_gbs = var.memory_in_gbs
    }
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = 50
  }

  create_vnic_details {
    subnet_id        = data.oci_core_subnets.existing.subnets[0].id
    assign_public_ip = true
    nsg_ids          = [oci_core_network_security_group.monitoring_nsg.id]
  }

  preserve_boot_volume = false

  metadata = {
    ssh_authorized_keys = file(pathexpand(var.ssh_public_key_path))
    user_data = base64encode(<<-EOF
      #!/bin/bash
      set -e

      # 1. Open port 3001 (Uptime Kuma) in Ubuntu iptables
      iptables -I INPUT 1 -p tcp --dport 3001 -j ACCEPT
      netfilter-persistent save || true

      # 2. Install Docker Engine & Compose v2
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -y
      apt-get install -y ca-certificates curl gnupg
      install -m 0755 -d /etc/apt/keyrings
      curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
      chmod a+r /etc/apt/keyrings/docker.gpg
      echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list
      apt-get update -y
      apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

      usermod -aG docker ubuntu
      systemctl enable docker
      systemctl start docker

      # 3. Start Uptime Kuma automatically on port 3001
      mkdir -p /opt/uptime-kuma
      cat <<'COMPOSE' > /opt/uptime-kuma/docker-compose.yml
      services:
        uptime-kuma:
          image: louislam/uptime-kuma:1
          container_name: uptime-kuma
          restart: unless-stopped
          volumes:
            - uptime-kuma-data:/app/data
          ports:
            - "3001:3001"
      volumes:
        uptime-kuma-data:
      COMPOSE

      docker compose -f /opt/uptime-kuma/docker-compose.yml up -d
    EOF
    )
  }
}
