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