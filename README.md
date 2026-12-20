# Azure CAF Enterprise Landing Zone

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.9.0-623CE4?logo=terraform)
![Azure](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure)
![Security](https://img.shields.io/badge/Security-SAST%20%7C%20SCA%20%7C%20DAST-success)
![CAF](https://img.shields.io/badge/Framework-Azure%20CAF-blue)

## Executive Summary

Enterprise-grade Azure Cloud Adoption Framework (CAF) Landing Zone implementing Management Group hierarchy, Hub-and-Spoke networking, Zero-Trust baselines, and automated CI/CD.

## Architecture Diagram

```mermaid
flowchart TD
    Root[CAF-Root Management Group] --> Platform[Platform]
    Root --> LZ[LandingZones]
    Root --> Sandbox[Sandbox]
    Platform --> Conn[Connectivity]
    Platform --> Id[Identity]
    Platform --> Mgmt[Management]
    Conn --> Hub[vnet-hub-prod-eus2-001<br/>AzureFirewallSubnet + AzureBastionSubnet]
    LZ --> Spoke[vnet-spoke-prod-eus2-001]
    Hub <-->|VNet Peering| Spoke
```

## Zero-Trust, Compliance & Governance Matrix

| Control | Standard | Implementation |
|---|---|---|
| Management Groups | Azure CAF | `CAF-Root` → `Platform` / `LandingZones` / `Sandbox` |
| Network Segmentation | NIST SP 800-53 SC-7 | Hub-and-Spoke with `AzureFirewallSubnet` & `AzureBastionSubnet` |
| Peering | CAF Connectivity | Bidirectional Hub-Spoke peering with forwarded traffic |

## CI/CD & DevSecOps Pipeline Architecture

### 1. GitHub Actions (`.github/workflows/`)
- **`infra-cicd.yml`**:
  - `terraform fmt -check` & `terraform validate`
  - **IaC SAST**: `tfsec` (hard-fail on high/critical) & `checkov` (SARIF uploaded to GitHub Security tab)
  - **OIDC Authentication**: Passwordless `azure/login@v2` using federated credentials
  - **Plan & Apply**: Automated `terraform plan` on PRs; gated `terraform apply` on `main`
- **`app-cicd.yml`** *(where applicable)*:
  - **Unit Tests**: `pytest`
  - **SAST**: `bandit` & `semgrep` (`p/python`, `p/owasp-top-ten`)
  - **SCA**: `pip-audit` for Python dependencies & `trivy` for container image vulnerabilities
  - **DAST**: `OWASP ZAP` baseline scan post-deployment

### 2. Azure DevOps (`pipelines/`)
- **`azure-pipelines-infra.yml`**: Multi-stage pipeline (`Validate_And_SAST` → `Plan` → `Apply` with `production` environment approval gate).
- **`azure-pipelines-app.yml`** *(where applicable)*: Multi-stage pipeline (`SAST_And_SCA` → `Build_And_Trivy` → `Deploy_And_DAST`).

---

## Prerequisites & OIDC Setup

1. **Azure CLI** (`>= 2.60`) & **Terraform** (`>= 1.9.0`)
2. **Remote State Backend**:
   ```bash
   az group create -n rg-tfstate-prod -l eastus2
   az storage account create -n sttfstateprod001 -g rg-tfstate-prod --sku Standard_LRS --min-tls-version TLS1_2
   az storage container create -n tfstate --account-name sttfstateprod001
   ```
3. **GitHub Secrets**: Configure `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` for OIDC.

## Quick Start

```bash
cd infra/environments/prod || cd infra
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```
