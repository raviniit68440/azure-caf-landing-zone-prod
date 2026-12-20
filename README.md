# Azure CAF Enterprise Landing Zone

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.9.0-623CE4?logo=terraform)
![Azure](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure)
![CAF](https://img.shields.io/badge/Framework-Azure%20CAF-blue)

Enterprise-grade Azure Cloud Adoption Framework (CAF) Landing Zone implementing Management Group hierarchy, Hub-and-Spoke networking, Zero-Trust baselines, and automated CI/CD.

## Architecture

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
