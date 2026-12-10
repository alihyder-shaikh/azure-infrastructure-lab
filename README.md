# Azure Infrastructure Lab — Terraform

**Hands-on Azure infrastructure deployment, automation, security and operations.**

A modular Terraform project demonstrating the deployment and management of Azure infrastructure, including Linux and Windows virtual machines, networking, identity-based storage access, PostgreSQL, monitoring, backups and container hosting.

## 1. Project Overview

I built this lab over approximately two days following my first technical interview for a Cloud Engineer position. The objective was to gain practical experience with Microsoft Azure beyond basic infrastructure provisioning.

The environment was deployed using Terraform, with additional configuration through cloud-init, PowerShell and Bash scripts. I also explored the Azure Portal for resource configuration, monitoring and operational management.

**Environment constraints:** The deployment uses a single Azure subscription because of free-tier account limitations. Resources are organized into separate resource groups for logical separation and easier management.

## 2. Architecture

```mermaid
flowchart TB
    Internet((Internet))

    subgraph Azure["Azure Subscription"]
        subgraph Core["Core Resource Group"]
            VNet["Virtual Network"]

            Bastion["Azure Bastion"]

            LB["Public Load Balancer"]

            subgraph Workload["Workload Subnet"]
                Linux["Ubuntu VM<br/>Nginx"]
                Windows["Windows Server VM<br/>IIS"]
            end

            subgraph Data["Data Subnet"]
                PostgreSQL["PostgreSQL Flexible Server"]
            end

            ACA["Azure Container Apps<br/>Nginx"]
        end

        subgraph Ops["Operations Resource Group"]
            Blob["Blob Storage<br/>Private Container"]
            Monitor["Azure Monitor"]
            LA["Log Analytics"]
            AG["Action Group"]
            RSV["Recovery Services Vault"]
            Budget["Cost Management Budget"]
        end
    end

    Internet --> LB
    LB --> Linux
    LB --> Windows
    Internet --> ACA

    Bastion --> Linux
    Bastion --> Windows

    Linux -->|Managed Identity| Blob
    Windows -->|Managed Identity| Blob

    Monitor --> LA
    Monitor --> AG
    AG --> Email["Email Notifications"]

    Linux --> RSV
    Windows --> RSV

    PostgreSQL -.->|Native Automated Backups| PostgreSQL
    Budget --> Email
```

*Conceptual architecture based on the deployed Terraform configuration. The Blob container is private, but a Private Endpoint is not configured.*

## 3. Infrastructure Components

| Area | Implementation |
|---|---|
| Networking | VNet, workload/data subnets, NSG and inbound access rules |
| Linux Compute | Ubuntu 22.04 VM running Nginx |
| Windows Compute | Windows Server 2022 VM running IIS |
| Secure Access | Azure Bastion Developer SKU; no public IPs on VMs |
| Load Balancing | Standard Public Load Balancer, TCP health probe and HTTP rule |
| Storage | Standard StorageV2, private Blob container, versioning and soft delete |
| Identity | System-assigned Managed Identities and container-scoped RBAC |
| Database | PostgreSQL Flexible Server 16 with private networking |
| VM Protection | Recovery Services Vault with daily backup policy |
| Monitoring | Azure Monitor, Log Analytics, metric and activity alerts |
| Container Hosting | Azure Container Apps running Nginx with HTTPS ingress |
| Cost Management | Monthly subscription budget and email notification thresholds |

## 4. Important Implementation Details

### Networking and Compute

- Virtual Network: `10.10.0.0/16`
- Workload subnet: `10.10.1.0/24`
- Data subnet: `10.10.2.0/24`
- Linux and Windows VMs use private IP addresses.
- Linux VM authentication uses SSH public-key authentication.
- Windows IIS installation is automated using Azure Custom Script Extension.
- Linux Nginx installation is automated using cloud-init.
- Both VM network interfaces are associated with the Load Balancer backend pool.

### Storage and Identity

The Storage Account uses:

- Standard StorageV2 with LRS replication.
- HTTPS-only traffic and TLS 1.2 minimum.
- Shared Key authorization disabled.
- Anonymous Blob access disabled.
- Blob versioning enabled.
- Seven-day Blob and container soft-delete retention.

Both VMs have system-assigned Managed Identities with `Storage Blob Data Contributor` permissions scoped to the `application-data` container.

### Database

PostgreSQL Flexible Server is deployed with:

- PostgreSQL version 16.
- Private networking through a delegated subnet.
- Private DNS zone and VNet link.
- Public network access disabled.
- Seven-day automated backup retention.
- Geo-redundant backup disabled.

### Container Hosting

Azure Container Apps runs the official `nginx:1.27-alpine` image.

The application uses external HTTPS ingress, with a configured replica range of 1–2.

## 5. Automation and Operational Testing

The repository includes:

| File | Purpose |
|---|---|
| `cloud-init.yaml` | Installs and configures Nginx on Linux |
| `iis-install.ps1` | Installs IIS and configures a test webpage |
| `upload_to_blob.sh` | Uploads files to Blob Storage using Linux Managed Identity |
| `upload_to_blob.ps1` | Uploads files to Blob Storage using Windows Managed Identity |

Verified activities:

- Bastion connectivity to both VMs.
- HTTP access to Nginx and IIS through the Load Balancer.
- HTTPS access to the Container Apps web server.
- Blob upload, download, listing and deletion from both VMs.
- Managed Identity authentication without storage account keys.
- Successful VM backup restoration.
- Azure Monitor alert email notifications received.

PostgreSQL automated backups are configured, but point-in-time recovery has not yet been tested.

## 6. Repository Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── locals.tf
├── providers.tf
├── versions.tf
├── environments/
│   └── dev/
├── modules/
│   ├── backup/
│   │   └── vm_backup/
│   ├── bastion/
│   ├── compute/
│   │   ├── linux_vm/
│   │   └── windows_vm/
│   ├── container_workload/
│   ├── cost_management/
│   ├── database/
│   ├── load_balancer/
│   ├── monitoring/
│   ├── network/
│   └── storage/
│       └── blob_storage/
├── scripts/
│   ├── linux/
│   └── windows/
└── docs/
    ├── monitoring-backup-recovery.md
    └── automation-and-validation.md
```

## 7. Terraform Requirements

- Terraform >= 1.6
- AzureRM provider ~> 4.0
- Azure CLI
- An active Azure subscription
- SSH key pair for Linux VM access

## 8. Deployment

Authenticate with Azure:

```powershell
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

Initialize and validate Terraform:

```powershell
terraform init
terraform fmt -recursive
terraform validate
```

Review the deployment plan:

```powershell
terraform plan -var-file="environments/dev/terraform.tfvars"
```

Apply the configuration:

```powershell
terraform apply -var-file="environments/dev/terraform.tfvars"
```

Supply the Windows and PostgreSQL administrator passwords securely through Terraform input variables. Do not commit credentials or sensitive variable files.

## 9. Future Improvements

Potential improvements for a production-oriented environment:

- Azure Blob remote Terraform state with lease-based locking.
- Azure Key Vault integration.
- PostgreSQL point-in-time recovery testing.
- Private Endpoints and additional network restrictions.
- Expanded application-level monitoring and health checks.
- CI/CD pipelines for Terraform validation and deployment.
- Documented patch management and recovery procedures.

---

**Disclaimer:** This is a learning and demonstration environment, not a production deployment. Some security, availability and operational improvements remain outstanding.