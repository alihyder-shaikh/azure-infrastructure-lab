# Automation and Validation

This document describes the automation scripts, Terraform deployment workflow and practical verification performed in the Azure infrastructure lab.

## 1. Infrastructure as Code

Terraform is used as the primary Infrastructure as Code tool.

The project is organized into modules to separate resource responsibilities and improve maintainability.

### Deployment Workflow

```mermaid
flowchart TD
    Config["Terraform Configuration"] --> Format["terraform fmt"]
    Format --> Validate["terraform validate"]
    Validate --> Plan["terraform plan"]
    Plan --> Review["Review Changes"]
    Review --> Apply["terraform apply"]
    Apply --> Azure["Azure Resources"]
```

### Terraform Commands

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Terraform uses its default local state backend in the current configuration. Remote state and state locking are planned improvements.

## 2. VM Provisioning Automation

### Linux — cloud-init

File:

`modules/compute/linux_vm/cloud-init.yaml`

The configuration automates:

- Package updates.
- Nginx installation.
- Custom webpage creation.
- Nginx service enablement and startup.

This removes the need to manually install and configure the web server after VM provisioning.

### Windows — Custom Script Extension

File:

`modules/compute/windows_vm/iis-install.ps1`

The script:

- Installs the Windows IIS Web Server role.
- Installs management tools.
- Creates a custom IIS start page displaying the hostname.

Terraform deploys the script through Azure Custom Script Extension.

## 3. Linux Blob Upload Automation

File:

`scripts/linux/upload_to_blob.sh`

The script uploads a local file to Azure Blob Storage using the VM's system-assigned Managed Identity.

### Authentication Flow

1. Requests an access token from the Azure Instance Metadata Service (IMDS).
2. Requests a token for the Azure Storage resource.
3. Uses the Bearer token to authenticate.
4. Uploads the file using the Azure Blob REST API.
5. Checks the HTTP response and reports success or failure.

### Usage

```bash
chmod +x scripts/linux/upload_to_blob.sh

./scripts/linux/upload_to_blob.sh \
  <storage-account> \
  application-data \
  /path/to/file.txt
```

An optional fourth argument allows a custom Blob name:

```bash
./scripts/linux/upload_to_blob.sh \
  <storage-account> \
  application-data \
  /path/to/file.txt \
  custom-folder/file.txt
```

When no Blob name is supplied, the script generates a path based on the hostname, UTC date and filename.

## 4. Windows Blob Upload Automation

File:

`scripts/windows/upload_to_blob.ps1`

The PowerShell script performs the equivalent upload operation using Windows Managed Identity.

It:

- Retrieves an OAuth access token through IMDS.
- Authenticates against Azure Storage using a Bearer token.
- Uploads a local file through `Invoke-RestMethod`.
- Reports successful uploads or errors.

### Usage

```powershell
.\scripts\windows\upload_to_blob.ps1 `
  -StorageAccount "<storage-account>" `
  -Path "C:\Temp\test.txt"
```

Optional parameters:

```powershell
.\scripts\windows\upload_to_blob.ps1 `
  -StorageAccount "<storage-account>" `
  -Container "application-data" `
  -Path "C:\Temp\test.txt" `
  -BlobName "custom-folder/test.txt"
```

## 5. Managed Identity and RBAC

Both VMs have system-assigned Managed Identities.

The Blob Storage module creates role assignments with:

| Setting | Value |
|---|---|
| Identity | Linux and Windows VM identities |
| Role | Storage Blob Data Contributor |
| Scope | Individual Blob container |
| Container | `application-data` |

This avoids storing storage account keys or credentials inside the upload scripts.

### Verification Results

| Operation | Linux VM | Windows VM |
|---|---|---|
| Managed Identity authentication | Verified | Verified |
| Blob upload | Verified | Verified |
| Blob listing | Verified | Verified |
| Blob download | Verified | Verified |
| Blob deletion | Verified | Verified |

The upload scripts specifically automate the upload operation. Listing, downloading and deleting were separately verified during the lab.

## 6. Additional Validation

| Component | Verification |
|---|---|
| Azure Bastion | Linux and Windows VM connectivity |
| Load Balancer | HTTP connectivity to Nginx and IIS |
| Container Apps | Nginx deployment and HTTPS access |
| Blob Storage | Identity-based operations from both VMs |
| VM Backup | Restoration successfully verified |
| Monitoring | Alert email notifications received |
| PostgreSQL | Automated backup configured; PITR not tested |

## 7. Future Automation Improvements

Potential next steps:

- CI/CD pipelines for Terraform formatting, validation and planning.
- Approval gates before infrastructure changes.
- Automated operational health checks.
- Backup verification and reporting scripts.
- Resource inventory and configuration checks.
- Centralized secrets management through Azure Key Vault.

## 8. Terraform State Management

The current project uses the default local Terraform state backend.

A future improvement is to configure Azure Storage Blob as the remote backend.

The AzureRM backend uses Blob leases for state locking.

Benefits include:

- Centralized state storage.
- Collaboration between operators.
- Protection against concurrent state modifications.
- Better state management for team workflows.

This capability has not yet been implemented in the current lab.