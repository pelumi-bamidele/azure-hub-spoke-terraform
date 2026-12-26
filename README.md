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
- [x] Compute and monitoring
- [x] Pipeline
- [ ] Governance
- [ ] Write-up and diagram

## How to run it
1. Sign in with `az login` and set the subscription:
   `$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)`
2. Create the remote state storage once:
   `cd bootstrap`, then `terraform init` and `terraform apply`
   Then copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and put in your own email and SSH public key.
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

## Phase 4: GitHub Actions pipeline

Terraform now runs from GitHub Actions instead of my laptop. This is still a lab, and I destroy it after each session.

| Workflow | What starts it | Needs my approval? |
|---|---|---|
| Plan | Opening a pull request | No, it only checks the code and shows the plan |
| Apply | Merging a change to the `terraform` folder, or a button | Yes |
| Destroy | A button, and typing `destroy` to confirm | Yes |

### Logging in to Azure
GitHub logs in with OIDC. Each job gets a short-lived token, and Azure only accepts it if it came from a pull request in this repo or from the `lab` environment. There is no client secret to leak or renew.

### Protecting main
Nobody can push straight to `main`, including me. Every change needs a pull request and a passing plan.

### What I tested
I merged a small change, approved it, and the pipeline built all 27 resources in under five minutes. I destroyed them the same way.

A destroy run waiting for my approval:

![Approval gate](docs/images/approval-gate.png)

The finished apply:

![Apply complete](docs/images/apply-complete.png)

The Azure Activity Log, showing that the pipeline's identity created the VM:

![Activity log](docs/images/activity-log.png)

My reasons and the known limits are in [docs/decisions.md](docs/decisions.md).
