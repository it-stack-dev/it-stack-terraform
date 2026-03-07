# it-stack-terraform

Terraform modules for provisioning the IT-Stack lab environment on **Azure**.

Supports two deployment modes:

| Mode | Description | Cost | Good for |
|------|-------------|------|---------|
| **Single VM** | All 20 services on one large VM via Docker Compose | ~$0.38–$1.01/hr | Labs 01–05, student accounts |
| **Multi VM** | Full 8-VM layout mirroring production | ~$2.03/hr | Lab 06, full HA testing |

---

## Prerequisites

1. [Terraform >= 1.5](https://developer.hashicorp.com/terraform/downloads)
2. [Azure CLI](https://aka.ms/installazurecliwindows) — `az login` first
3. SSH key pair — `ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa`

---

## Quick Start (Single VM — Azure Student)

```powershell
cd environments\single-vm
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: paste your SSH public key
terraform init
terraform plan
terraform apply
```

Output includes the public IP and SSH command.  
**Cost: ~$3/day at 8hrs (Standard_D8s_v4)**

## Full 8-VM Lab (Production Layout)

```powershell
cd C:\IT-Stack\it-stack-dev\repos\meta\it-stack-terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: paste your SSH public key
terraform init
terraform plan
terraform apply
```

**Cost: ~$16/day at 8hrs (all VMs running)**

---

## Cost Control

```powershell
# Stop all VMs (no compute charge while stopped)
..\..\..\..\scripts\azure\teardown-azure-lab.ps1 -StopOnly

# Start them back up
..\..\..\..\scripts\azure\teardown-azure-lab.ps1 -StartAll

# Delete everything
..\..\..\..\scripts\azure\teardown-azure-lab.ps1 -DeleteAll
```

Or via Terraform:
```powershell
terraform destroy
```

---

## Directory Structure

```
it-stack-terraform/
├── main.tf                          # Shared infra: RG, VNet, NSG, DNS
├── vms.tf                           # 8-VM cluster module calls
├── variables.tf                     # Input variables
├── outputs.tf                       # Outputs (IPs, SSH commands)
├── providers.tf                     # Azure provider
├── terraform.tfvars.example         # Variable template
├── .gitignore                       # Excludes *.tfstate, *.tfvars
├── modules/
│   └── lab-vm/                      # Reusable VM module
│       ├── main.tf                  # NIC, VM, auto-shutdown, cloud-init
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    └── single-vm/                   # Standalone single-VM deployment
        ├── main.tf
        └── terraform.tfvars.example
```

---

## Or Use the Azure CLI Script (No Terraform Required)

```powershell
# Single VM
.\scripts\azure\deploy-azure-lab.ps1 -Mode SingleVM

# Full 8-VM cluster
.\scripts\azure\deploy-azure-lab.ps1 -Mode MultiVM

# Dry run (preview)
.\scripts\azure\deploy-azure-lab.ps1 -Mode SingleVM -DryRun
```

See [scripts/azure/](../../scripts/azure/) for both scripts.
IT-Stack: Terraform modules for infrastructure provisioning
