## Phase 3: compute, monitoring and backup

### VM size
I wanted a B1s but this subscription can't use it (NotAvailableForSubscription). The B-series v2 sizes were listed as available, but my quota for them was 0, and the apply failed with a 409 error. Size availability and quota are two separate checks. `az vm list-skus` shows what is available and `az vm list-usage` shows what I'm allowed to deploy. I ended up on Standard_F2als_v6 (2 vCPU, 4 GiB), which was available and had quota.

### No public IP on the VM
The VM has no public IP and only accepts SSH keys (password login is off). The NSG allows SSH only from the Bastion subnet and denies other traffic inside the virtual network. I reach the VM through Azure Bastion.

### Bastion SKU and cost
The free Developer SKU can't reach a VM in a peered spoke network, so I used Basic. It bills by the hour (about 15 to 20p), so it is behind an `enable_bastion` variable that defaults to false. I switch it on only when I need to connect, then switch it off again.

### Monitoring
Log Analytics keeps 30 days of data with a daily cap of 0.1 GB, to keep the cost down. NSG logs go into the workspace. The CPU alert uses the built-in Percentage CPU metric, so it needs no agent. It fires when the average CPU is above 80% over 5 minutes, at severity 2, and emails me through an action group. My email address lives in a gitignored `terraform.tfvars` file, not in the repo.

### Backup
A Recovery Services vault with locally redundant storage, and a daily backup at 23:00 UTC kept for 7 days. New vaults have soft delete switched on and Azure won't let you turn it off, so `terraform destroy` couldn't remove the vault at first. I fixed it with two settings in the provider's `recovery_service` block: delete the backup data when protection is removed, and purge anything left in soft delete.

### What I tested
- The CPU alert: I ran stress-ng on both cores and the alert email arrived.
- The backup: I ran a manual backup and it completed.
- A restore: I restored the OS disk into a separate resource group, checked it, then deleted that group.

### Known limits
- Default outbound access is still on for the subnets.
- The backup retention is short, to keep things cheap.
- This is a lab and was destroyed after each session.

## Phase 4: pipeline

### OIDC instead of a client secret
A client secret is a password that can leak or expire. With OIDC, GitHub gives each job a short-lived token and Azure checks where it came from. I set up two rules: one for pull requests and one for the `lab` environment. Newer repos have ID numbers in the token's subject, so the rules include them.

### Roles
The pipeline has Contributor on the subscription to build and delete resources. It also has Storage Blob Data Contributor on the state storage account, because Contributor alone doesn't give direct access to the data inside it. I didn't use Owner because the pipeline didn't need to give out permissions at this point. That changed in Phase 5, below.

### Approval before apply and destroy
Both use the `lab` environment, which waits for me to approve. They also share a concurrency group, so they can't run at the same time.

### Values the runner needs
The runner doesn't have my SSH key file or my `terraform.tfvars`. The public key is now passed in as text, and the workflow gets it and my alert email from GitHub secrets.

### Known limits
- Plan and apply use the same identity, so the plan job has more access than it needs. In a company I'd give plan its own identity with read-only access to resources.
- I approve the apply after reading the plan on the pull request. The apply job then makes a fresh plan, so the two could differ if something changed in between.
- I'm the only reviewer, so I approve my own deployments. A team would have someone else do it.

## Phase 5: governance

### A separate folder and state file
I destroy the lab after every session. If the rules were in the same state file, they would go too. Keeping them in `governance` with their own state means they stay on, and they are already in place the next time I build the lab.

The network operator role is the exception. It applies to the hub resource group, so it lives with the lab and comes and goes with it.

### Extra access for the pipeline
Contributor can't assign policies or roles. I could have made the pipeline Owner, but then it could give anyone any access, including itself. I added two smaller roles by hand:
- Resource Policy Contributor, so it can manage policies.
- Role Based Access Control Administrator, with a condition. It can only give out Network Contributor, and only to the network operators group.

### Built-in policies
Microsoft already has policies for allowed locations and required tags, so I used those and didn't write my own. Each one needed a second policy for resource groups, because the first only covers the resources.

### Watch first, then block
I set the tag rules to `enforce = false` at first, so they reported problems without blocking anything. Everything I had built had both tags. These didn't:
- `NetworkWatcherRG` and the network watcher in it.
- `AzureBackupRG_uksouth_1` and the restore point in it, which Azure made when I ran a VM backup.

I can't make Azure add my tags to those, and blocking them could have stopped my backups. I excluded the two groups with `not_scopes` and then set `enforce = true`.

### A group for the network operators
The role goes to an Entra group and not to a person. If someone joins or leaves, I change the group's members and the Terraform code stays the same.

### Budget
£10 a month with emails at 50% and 90%. It starts on 1 January 2027, because Azure can refuse a start date in a past month. My email address is marked as sensitive so it doesn't show in the plan, which anyone can read on a public repo.

### Known limits
- The plan job shares the pipeline's identity, so it now has the policy and role access too, without needing my approval. A separate read-only identity for plan matters more than it did in Phase 4.
- Only the `plan` check is required before a merge. `plan-governance` runs, but it isn't a required check yet.
- The exception list uses exact names. If Azure Backup makes a group with a different number at the end, I'd need to add it.
- I tested the exception by creating a group with the same name as Azure's. I haven't run a full VM backup since I turned blocking on.
- The network operators group has no members yet, so I haven't tested the role by signing in as one.
