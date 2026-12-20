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
- [x] Hub-and-spoke network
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

   ## Phase 3: VM, monitoring and backup

This is a lab. I build it, test it, and destroy it after each session. It isn't a live production system.

In this phase I added:
- One small Linux VM in the app spoke. It has no public IP and I reach it through Azure Bastion with an SSH key.
- A Log Analytics workspace that collects the app spoke's NSG logs.
- An alert that emails me when CPU is above 80% for 5 minutes.
- Azure Backup for the VM, with a daily backup.

### Cost
The VM costs a few pence an hour. Bastion costs about 15 to 20p an hour, so it is off by default (`enable_bastion = false`). I switch it on to connect and switch it off straight after. I run `terraform destroy` at the end of every session.

### What I tested
**CPU alert.** I ran `stress-ng --cpu 2` on the VM. CPU went to about 100% and the alert email arrived a few minutes later.

![CPU spike](docs/images/cpu-spike.png)
![Alert email](docs/images/alert-email.png)

**Backup and restore.** I ran a backup and restored the disk into a separate resource group to check it worked, then deleted it.

![Backup jobs](docs/images/backup-jobs.png)
![Backup items](docs/images/backup-items.png)
![Restored disk](docs/images/restored-disk.png)

The network from Phase 2, with both peerings connected:

![Hub peerings](docs/images/hub-peerings.png)

### Things that went wrong
My notes on the VM size and quota problems, and the backup soft delete issue, are in [docs/decisions.md](docs/decisions.md).