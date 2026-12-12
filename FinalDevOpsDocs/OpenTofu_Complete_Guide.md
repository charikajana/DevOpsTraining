# OpenTofu (`tofu`) — Complete Guide (Concepts, Comparisons, Installation & Commands)

This guide explains **what OpenTofu is**, **why we use it**, **how it compares to other paid and open-source IaC(Infrastructure as Code) tools**, **how to install it**, and **every essential `tofu` command with examples and expected outcomes**.

---

## 1. What Is OpenTofu?

**OpenTofu** is a **100% free and open-source Infrastructure as Code (IaC)** tool managed under the **Linux Foundation / CNCF**.

* **What does IaC (Infrastructure as Code) mean?** It means **managing and creating cloud servers, networks, databases, and firewalls using code files** (`.tf`) instead of clicking buttons manually in the cloud web console. Just like application code, your infrastructure code can be saved in Git, reviewed, and reused to build identical environments every time.
Instead of clicking manually through the Oracle Cloud, AWS, or Google Cloud web console to create networks, firewalls, and VMs, you describe your infrastructure in human-readable **`.tf` configuration files** — and OpenTofu creates, updates, and destroys those cloud resources automatically.

* **Origin:** OpenTofu is the open-source fork of HashiCorp Terraform (created in 2023 when Terraform changed to a restrictive Business Source License).
* **Drop-in Compatibility:** Existing `.tf` files, modules, and cloud providers (`oracle/oci`, `hashicorp/aws`, `hashicorp/google`) work seamlessly in OpenTofu.

---

## 2. Why Are We Using OpenTofu?

| Manual Cloud Console Clicks (Without IaC) | With OpenTofu (`tofu`) |
|---|---|
| Slow, repetitive clicking for VCN, Subnet, Firewall, Route Table, and VM | One command (`tofu apply`) creates all 6 resources in ~40 seconds |
| Easy to forget a port or misconfigure a rule between Test and Prod | Exact same `.tf` blueprint creates identical Test, Prod, and DB VMs |
| No history of who changed what | `.tf` files live in **Git**, with full PR review and commit history |
| Hard to clean up leftover billable cloud resources | One command (`tofu destroy`) cleanly deletes everything it created |

---

## 3. Paid vs. Open-Source IaC Tools Comparison

| Tool | License & Cost | Language | Strengths | Limitations / Why Not Chosen |
|---|---|---|---|---|
| **OpenTofu (Chosen)** | **100% Free & Open-Source (MPL 2.0)** | HCL (`.tf`) | Zero license restrictions; drop-in Terraform compatible; built-in state encryption; multi-cloud (`OCI`, `GCP`, `AWS`, `Azure`). | Newer ecosystem name (though 100% compatible with Terraform providers). |
| **Terraform (HashiCorp)** | **BSL 1.1 (Source-available)** + Paid HCP Terraform | HCL (`.tf`) | Industry pioneer; huge provider ecosystem. | Commercial/SaaS restrictions under BSL 1.1; state encryption not built-in on OSS. |
| **Pulumi** | Open-source CLI + **Paid Pulumi Cloud** | Python, TypeScript, Go | Uses real programming languages instead of HCL. | Steeper learning curve for ops teams; default state backend pushes paid cloud. |
| **AWS CloudFormation / Azure Bicep** | Free (bundled with cloud) | YAML / JSON / Bicep | Deep native integration with one cloud. | **Vendor lock-in** — cannot manage Oracle Cloud or Google Cloud. |
| **Ansible** | Free & Open-Source (GPL) + Paid AAP | YAML | Great for configuring software *inside* VMs. | Not designed for full cloud resource state lifecycle (VCN/Subnet tracking). |
| **Crossplane** | Free & Open-Source (Apache 2.0) | Kubernetes YAML | GitOps-native via Kubernetes CRDs. | Heavy — requires an always-on Kubernetes cluster just to provision VMs. |

---

## 4. Why We Choose OpenTofu Only

1. **Truly Open-Source (Zero License Traps):** Backed by the Linux Foundation with an MPL 2.0 license — free for students, startups, and enterprises forever.
2. **Multi-Cloud Ready:** The same `tofu` CLI works with **Oracle Cloud (`oci`)**, **Google Cloud (`google`)**, **AWS (`aws`)**, and **Azure (`azurerm`)**.
3. **Single Lightweight Binary:** No daemon, no server, and no database required to run locally on Windows, macOS, or Linux.
4. **Safe Preview Before Changing Cloud:** `tofu plan` shows the exact diff (`+ create`, `~ update`, `- destroy`) before touching your cloud account.

---

## 5. Installation Guide (Windows, macOS & Linux)

### 5.1 Windows
* **Option A — Using `winget` (Recommended):**
  ```powershell
  winget install --id OpenTofu.Tofu -e --source winget
  ```
* **Option B — Manual Zip:**
  1. Download the Windows `.zip` from `https://opentofu.org/docs/intro/install/standalone/`.
  2. Extract `tofu.exe` to `C:\Tools\tofu\` and add `C:\Tools\tofu` to your Windows **PATH**.
  3. Close and reopen **PowerShell**.

### 5.2 macOS & Ubuntu Linux
* **macOS:**
  ```bash
  brew install opentofu
  ```
* **Ubuntu / Debian:**
  ```bash
  curl --proto '=https' --tlsv1.2 -fsSL https://get.opentofu.org/install-opentofu.sh -o install-opentofu.sh
  chmod +x install-opentofu.sh
  ./install-opentofu.sh --install-method deb
  ```

### 5.3 Verify Installation
```powershell
tofu version
```
* **Expected Outcome:**
  ```text
  OpenTofu v1.9.x
  on windows_amd64
  ```

---

## 6. Standard OpenTofu Project Files Explained

| File | Purpose | Commit to Git? |
|---|---|---|
| `versions.tf` | Declares OpenTofu version & cloud provider (`oracle/oci`, `hashicorp/google`) | **Yes** |
| `variables.tf` | Declares input variables (`compartment_ocid`, `vm_shape`, `db_password`) | **Yes** |
| `main.tf` | Defines cloud resources (VCN, Subnet, Firewall, VM, `user_data` script) | **Yes** |
| `outputs.tf` | Prints useful values after creation (`public_ip`, `ssh_command`) | **Yes** |
| `terraform.tfvars.example` | Safe template showing which variables a teammate must fill in | **Yes** |
| `terraform.tfvars` | Your actual OCIDs, IPs, and passwords | **NO** (add to `.gitignore`) |
| `terraform.tfstate` | Tracks live cloud resource IDs created by OpenTofu | **NO** (add to `.gitignore`) |

---

## 7. Essential OpenTofu Commands (With Examples & Expected Outcomes)

### 7.1 `tofu init` — Initialize Working Directory & Download Providers
* **What it does:** Reads `versions.tf`, downloads the required cloud provider plugin (e.g. `oracle/oci`), and creates `.terraform.lock.hcl`.
* **Example:**
  ```powershell
  cd c:\Chari_Local\DevOpsTraining\oci-app-opentofu
  tofu init
  ```
* **Expected Outcome:**
  ```text
  Initializing provider plugins...
  - Installing oracle/oci v9.16.0...
  OpenTofu has been successfully initialized!
  ```

### 7.2 `tofu fmt` — Auto-Format `.tf` Files
* **What it does:** Formats all `.tf` files in the folder to standard indentation and alignment.
* **Example:**
  ```powershell
  tofu fmt
  ```
* **Expected Outcome:** Prints the names of any files reformatted (or nothing if already cleanly formatted).

### 7.3 `tofu validate` — Check Syntax & Variable References
* **What it does:** Checks `.tf` syntax and internal references offline without calling the cloud API.
* **Example:**
  ```powershell
  tofu validate
  ```
* **Expected Outcome:**
  ```text
  Success! The configuration is valid.
  ```

### 7.4 `tofu plan` — Preview Changes Before Touching Cloud
* **What it does:** Compares your `.tf` code against `terraform.tfstate` and live cloud resources, then shows what will be added, changed, or destroyed.
* **Example:**
  ```powershell
  tofu plan
  ```
* **Expected Outcome:**
  ```text
  Plan: 6 to add, 0 to change, 0 to destroy.
  ```

### 7.5 `tofu apply` — Create or Update Cloud Infrastructure
* **What it does:** Executes the plan and provisions real resources in Oracle Cloud / GCP / AWS.
* **Example:**
  ```powershell
  tofu apply
  # Or skip the "yes" confirmation prompt:
  tofu apply -auto-approve
  ```
* **Expected Outcome:**
  ```text
  Apply complete! Resources: 6 added, 0 changed, 0 destroyed.

  Outputs:
  app_public_ip = "129.225.110.53"
  ssh_command   = "ssh ubuntu@129.225.110.53"
  ```

### 7.6 `tofu output` — Read Saved Output Values
* **What it does:** Prints values defined in `outputs.tf` from `terraform.tfstate` without re-applying.
* **Example:**
  ```powershell
  tofu output
  # Or get a single raw value for scripts/CI:
  tofu output -raw app_public_ip
  ```
* **Expected Outcome:**
  ```text
  129.225.110.53
  ```

### 7.7 `tofu state list` & `tofu state show` — Inspect Tracked Resources
* **What it does:** Lists or inspects the exact cloud resources currently managed in `terraform.tfstate`.
* **Example:**
  ```powershell
  tofu state list
  tofu state show oci_core_instance.app_vm
  ```
* **Expected Outcome:**
  ```text
  oci_core_default_route_table.app_rt
  oci_core_default_security_list.app_sl
  oci_core_instance.app_vm
  ...
  ```

### 7.8 `tofu -chdir=<folder> <command>` — Run From Any Parent Directory
* **What it does:** Runs a `tofu` command against a subfolder without `cd`-ing into it.
* **Example:**
  ```powershell
  tofu -chdir=oci-db-opentofu output
  ```
* **Expected Outcome:** Prints the DB VM outputs directly from the repo root.

### 7.9 `tofu destroy` — Tear Down All Managed Cloud Resources
* **What it does:** Deletes every resource created by this OpenTofu configuration (VM, Subnet, Firewall, IGW, VCN) to keep your cloud account clean.
* **Example:**
  ```powershell
  tofu destroy
  ```
* **Expected Outcome:**
  ```text
  Destroy complete! Resources: 6 destroyed.
  ```

---

## 8. Common OpenTofu Errors & Quick Fixes

| Error Message | Cause | Fix |
|---|---|---|
| `Invalid reference` on `${VAR}` inside `user_data` | OpenTofu tries to interpolate `${VAR}` as a Terraform variable instead of a Bash variable. | Escape Bash variables as `$${VAR}` inside `<<-EOF` heredocs. |
| `Attempt to index null value` on data source | Placeholder `compartment_ocid` or invalid OCI auth in `~/.oci/config`. | Set your real `compartment_ocid` in `terraform.tfvars` and check `~/.oci/config`. |
| `500-InternalError, Out of host capacity` | Oracle Cloud region (`ap-hyderabad-1`) has no free `A1.Flex` ARM slots right now. | Use `VM.Standard.E2.1.Micro` + Swap, retry later, or upgrade to PAYG (still ₹0 within Always Free). |
| `Backend initialization required` | `tofu init` has not been run yet in that folder. | Run `tofu init` first. |
