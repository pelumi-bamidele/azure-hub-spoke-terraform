# Azure hub-and-spoke network in Terraform

Work in progress. A lab build of an Azure hub-and-spoke network, written in Terraform and deployed through GitHub Actions with OIDC.

## Planned
- Hub VNet with Azure Bastion, plus two spokes built from one reusable module
- A Linux VM with no public IP, monitoring, alerts and backup
- Azure Policy, a budget and scoped RBAC
- Remote state in Azure Storage
- Plan on pull request, apply on merge with approval

## Progress
- [x] Tooling, budget alert and repo set up
- [x] Remote state
- [ ] Hub-and-spoke network
- [ ] Compute and monitoring
- [ ] Pipeline
- [ ] Governance
- [ ] Write-up and diagram
