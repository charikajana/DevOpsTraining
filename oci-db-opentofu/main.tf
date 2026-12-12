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

# 3. Virtual Cloud Network (VCN) for DB VM
resource "oci_core_vcn" "db_vcn" {
  compartment_id = var.compartment_ocid
  cidr_blocks    = ["10.1.0.0/16"]
  display_name   = "${var.instance_name}-vcn"
  dns_label      = "dbvcn"
}

resource "oci_core_internet_gateway" "db_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.db_vcn.id
  display_name   = "${var.instance_name}-igw"
  enabled        = true
}

resource "oci_core_default_route_table" "db_rt" {
  manage_default_resource_id = oci_core_vcn.db_vcn.default_route_table_id
  route_rules {
    network_entity_id = oci_core_internet_gateway.db_igw.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }
}

# 4. Firewall (Security List): Open Port 22 (SSH), Port 3001 (Uptime Kuma), and Port 5432 (PostgreSQL)
resource "oci_core_default_security_list" "db_sl" {
  manage_default_resource_id = oci_core_vcn.db_vcn.default_security_list_id

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  # SSH
  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"
    tcp_options {
      min = 22
      max = 22
    }
  }

  # Uptime Kuma (External Monitoring UI)
  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"
    tcp_options {
      min = 3001
      max = 3001
    }
  }

  # PostgreSQL
  ingress_security_rules {
    protocol = "6" # TCP
    source   = var.allowed_postgres_cidr
    tcp_options {
      min = 5432
      max = 5432
    }
  }
}

resource "oci_core_subnet" "db_subnet" {
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.db_vcn.id
  cidr_block        = "10.1.1.0/24"
  display_name      = "${var.instance_name}-subnet"
  dns_label         = "dbsubnet"
  route_table_id    = oci_core_vcn.db_vcn.default_route_table_id
  security_list_ids = [oci_core_vcn.db_vcn.default_security_list_id]
}

# 5. Always Free Ubuntu 24.04 DB VM + Auto-Install PostgreSQL 16
resource "oci_core_instance" "db_vm" {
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
    subnet_id        = oci_core_subnet.db_subnet.id
    assign_public_ip = true
  }

  preserve_boot_volume = false

  metadata = {
    ssh_authorized_keys = file(pathexpand(var.ssh_public_key_path))
    user_data = base64encode(<<-EOF
      #!/bin/bash
      set -e

      # 1. Add 2 GB swap so 1 GB E2.1.Micro handles PostgreSQL + Uptime Kuma smoothly
      if [ ! -f /swapfile ]; then
        fallocate -l 2G /swapfile
        chmod 600 /swapfile
        mkswap /swapfile
        swapon /swapfile
        echo '/swapfile none swap sw 0 0' >> /etc/fstab
      fi

      # 2. Open ports 3001 (Uptime Kuma) and 5432 (PostgreSQL) in Ubuntu iptables
      iptables -I INPUT 1 -p tcp -m multiport --dports 3001,5432 -j ACCEPT
      netfilter-persistent save || true

      # 3. Install PostgreSQL, tzdata-legacy (for Windows Asia/Calcutta), and utilities
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -y
      apt-get install -y postgresql postgresql-contrib tzdata-legacy ca-certificates curl gnupg

      # 4. Configure PostgreSQL to accept remote connections
      PG_VER=$(ls /etc/postgresql | sort -V | tail -n 1)
      PG_CONF="/etc/postgresql/$${PG_VER}/main/postgresql.conf"
      PG_HBA="/etc/postgresql/$${PG_VER}/main/pg_hba.conf"

      sed -i "s/^#listen_addresses = 'localhost'/listen_addresses = '*'/" "$PG_CONF"
      echo "host all all 0.0.0.0/0 scram-sha-256" >> "$PG_HBA"

      systemctl enable postgresql
      systemctl restart postgresql

      # 5. Create application database and user
      sudo -u postgres psql -c "CREATE USER ${var.db_user} WITH PASSWORD '${var.db_password}';" || true
      sudo -u postgres psql -c "CREATE DATABASE ${var.db_name} OWNER ${var.db_user};" || true
      sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE ${var.db_name} TO ${var.db_user};"

      # 6. Install Docker & start Uptime Kuma on port 3001
      install -m 0755 -d /etc/apt/keyrings
      curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
      chmod a+r /etc/apt/keyrings/docker.gpg
      echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list
      apt-get update -y
      apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
      usermod -aG docker ubuntu
      systemctl enable docker
      systemctl start docker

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
