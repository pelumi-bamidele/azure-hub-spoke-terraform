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
- [x] Governance
- [ ] Write-up and diagram

## How to run it
1. Sign in with `az login` and set the subscription:
   `$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)`
2. Create the remote state storage once:
   `cd bootstrap`, then `terraform init` and `terraform apply`
   Then copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and put in your own email, SSH public key and the object ID of an Entra group for the network operators.
3. Use it from the main project:
   `cd ../terraform`, then `terraform init`, `terraform plan` and `terraform apply`
4. Tear down when finished: `terraform destroy` in `terraform/`.
   The state storage account is protected with `prevent_destroy` and is kept.
   If you ran a VM backup, check for a leftover `AzureBackupRG_uksouth_1` resource group and delete it. Azure makes that one, so Terraform doesn't know about it.
5. The governance rules are separate. Create `governance/terraform.tfvars` with your `alert_email`, then run the same commands in `governance/`.
   Your account needs to be able to assign policies on the subscription.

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
| Governance apply | Merging a change to the `governance` folder, or a button | Yes |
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

## Phase 5: Governance

This phase adds rules for how the subscription can be used. They live in their own `governance` folder with their own state file, so destroying the lab doesn't remove them.

| Control | What it does |
|---|---|
| Allowed regions | Blocks anything outside UK South and UK West |
| Required tags | Blocks resources and resource groups without an `owner` and `environment` tag |
| Budget | Emails me at 50% and 90% of £10 a month. It warns me, but it doesn't stop the spending |
| Network operator role | Gives one Entra group Network Contributor on the hub resource group and nowhere else |

I also fixed a gap from Phase 3. The data spoke's NSG wasn't sending its logs to Log Analytics, and now it does.

### What I tested

| Test | Result |
|---|---|
| Create a resource group in West Europe | Blocked |
| Create one in UK South with no tags | Blocked |
| Create one in UK South with both tags | Allowed |
| Create Azure's own backup group with no tags | Allowed, because it's on the exception list |

I'm Owner on the subscription and the rules still blocked me.

![Policy blocking a resource group with no tags](docs/images/policy-blocked.png)

I haven't seen the budget email yet. The budget starts on 1 January 2027.

### Things that went wrong
**The tag rule would have blocked Azure's own backup group.** I ran the tag rules in watch-only mode first, built the lab and took a VM backup. Azure had created a resource group and a restore point with no tags. I added an exception for the groups Azure manages, then turned blocking on.

**I broke the pipeline.** When I added a new variable to the workflows, I pasted it over the SSH key line. The plan failed on the pull request, so the mistake never reached `main`.

**Destroy left something behind.** After `terraform destroy`, the backup group was still there with a copy of the VM's disk in it. Terraform hadn't created it, so it didn't remove it. I deleted it by hand and now check for it each time.

My reasons and the known limits are in [docs/decisions.md](docs/decisions.md).
