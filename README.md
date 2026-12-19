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

## How to run it
1. Sign in with `az login` and set the subscription:
   `$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)`
2. Create the remote state storage once:
   `cd bootstrap`, then `terraform init` and `terraform apply`
3. Use it from the main project:
   `cd ../terraform`, then `terraform init`, `terraform plan` and `terraform apply`
4. Tear down when finished: `terraform destroy` in `terraform/`.
   The state storage account is protected with `prevent_destroy` and is kept.