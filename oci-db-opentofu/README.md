# Oracle Cloud Dedicated DB VM (OpenTofu)

Provisions a separate **Ubuntu 24.04 Always Free VM** on Oracle Cloud (OCI) and automatically installs & configures **PostgreSQL** on first boot via `cloud-init`.

---

## 1. Oracle Cloud Always Free VM Limits (Quick Reference)

| Resource | Always Free Quota (Per Tenancy) | Notes for App VM + DB VM |
|---|---|---|
| **AMD Micro VMs (`VM.Standard.E2.1.Micro`)** | **Up to 2 VMs** (1 OCPU, 1 GB RAM each) | Ideal for 1 App VM + 1 DB VM |
| **ARM Ampere VMs (`VM.Standard.A1.Flex`)** | **Up to 4 OCPUs & 24 GB RAM total** | Split across 1–4 VMs (e.g., 2 OCPUs/12 GB each) |
| **Boot / Block Storage** | **200 GB total** | Up to **4 VMs × 50 GB** boot volume |
| **VCNs (Virtual Cloud Networks)** | **2 VCNs** | App VM uses VCN 1 (`10.0.0.0/16`); DB VM uses VCN 2 (`10.1.0.0/16`) |

---

## 2. How to Run This Script

```powershell
cd c:\Chari_Local\DevOpsTraining\oci-db-opentofu
copy terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your compartment_ocid and db_password

tofu init
tofu plan
tofu apply
```

*(Note: Wait ~2 minutes after `tofu apply` finishes for `cloud-init` to complete installing PostgreSQL.)*

---

## 3. Verify PostgreSQL on the DB VM

1. SSH into the DB VM (using the `ssh_command` output):
   ```bash
   ssh ubuntu@<DB_PUBLIC_IP>
   sudo systemctl status postgresql
   sudo ss -tlnp | grep 5432
   ```
2. Test from **DBeaver** on your laptop:
   * Host: `<DB_PUBLIC_IP>`, Port: `5432`, Database: `appdb`, User: `app`, Password: `<db_password>`
3. Restrict firewall (recommended after testing):
   * Set `allowed_postgres_cidr = "<APP_VM_PUBLIC_IP>/32"` in `terraform.tfvars` and run `tofu apply`.
