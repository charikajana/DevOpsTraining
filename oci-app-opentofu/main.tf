# 1. Discover Availability Domain
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_ocid
}

# 2. Discover Latest Canonical Ubuntu 24.04 Image matching the chosen shape
data "oci_core_images" "ubuntu" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = var.vm_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# 3. Virtual Cloud Network (VCN) for App VM
resource "oci_core_vcn" "app_vcn" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = ["10.0.0.0/16"]
  display_name   = "${var.instance_name}-vcn"
  dns_label      = "appvcn"
}

resource "oci_core_internet_gateway" "app_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.app_vcn.id
  display_name   = "${var.instance_name}-igw"
  enabled        = true
}

resource "oci_core_default_route_table" "app_rt" {
  manage_default_resource_id = oci_core_vcn.app_vcn.default_route_table_id
  route_rules {
    network_entity_id = oci_core_internet_gateway.app_igw.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }
}

# 4. Firewall (Security List): Open Ports 22 (SSH), 80, 443, 3001 (Uptime Kuma), 8000 (Test), 8080 (Prod), 9999 (Dozzle)
resource "oci_core_default_security_list" "app_sl" {
  manage_default_resource_id = oci_core_vcn.app_vcn.default_security_list_id

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  dynamic "ingress_security_rules" {
    for_each = [22, 80, 443, 3001, 8000, 8080, 9999]
    content {
      protocol = "6" # TCP
      source   = "0.0.0.0/0"
      tcp_options {
        min = ingress_security_rules.value
        max = ingress_security_rules.value
      }
    }
  }
}

resource "oci_core_subnet" "app_subnet" {
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.app_vcn.id
  cidr_block        = "10.0.1.0/24"
  display_name      = "${var.instance_name}-subnet"
  dns_label         = "appsubnet"
  route_table_id    = oci_core_vcn.app_vcn.default_route_table_id
  security_list_ids = [oci_core_vcn.app_vcn.default_security_list_id]
}

# 5. Always Free Ubuntu 24.04 App VM + Auto-Install Docker Engine & Compose
resource "oci_core_instance" "app_vm" {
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
    subnet_id        = oci_core_subnet.app_subnet.id
    assign_public_ip = true
  }

  preserve_boot_volume = false

  metadata = {
    ssh_authorized_keys = file(pathexpand(var.ssh_public_key_path))
    user_data = base64encode(<<-EOF
      #!/bin/bash
      set -e

      # 1. Add 2 GB swap so 1 GB E2.1.Micro handles Test + Prod + Monitoring smoothly
      if [ ! -f /swapfile ]; then
        fallocate -l 2G /swapfile
        chmod 600 /swapfile
        mkswap /swapfile
        swapon /swapfile
        echo '/swapfile none swap sw 0 0' >> /etc/fstab
      fi

      # 2. Open app & monitoring ports in Ubuntu iptables (above default REJECT rules)
      iptables -I INPUT 1 -p tcp -m multiport --dports 80,443,3001,8000,8080,9999 -j ACCEPT
      netfilter-persistent save || true

      # 3. Install Docker Engine & Docker Compose v2 plugin
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -y
      apt-get install -y ca-certificates curl gnupg
      install -m 0755 -d /etc/apt/keyrings
      curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
      chmod a+r /etc/apt/keyrings/docker.gpg
      echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list
      apt-get update -y
      apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

      # 3. Allow 'ubuntu' user to run docker without sudo
      usermod -aG docker ubuntu
      systemctl enable docker
      systemctl start docker
    EOF
    )
  }
}
