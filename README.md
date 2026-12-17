# Azure Hub-and-Spoke Network with Terraform

A hub-and-spoke network in Azure built entirely with Terraform: 3 VNets, bidirectional peering, subnet NSGs and test VMs, used to prove that VNet peering is non-transitive.

## What it builds (21 resources)

| VNet | Address space | Subnet | Test VM |
|---|---|---|---|
| vnet-hub | 10.0.0.0/16 | snet-shared 10.0.1.0/24 | vm-hub 10.0.1.4 |
| vnet-spoke1 | 10.1.0.0/16 | snet-workload 10.1.1.0/24 | vm-spoke1 10.1.1.4 |
| vnet-spoke2 | 10.2.0.0/16 | snet-workload 10.2.1.0/24 | vm-spoke2 10.2.1.4 |

- Hub-to-spoke VNet peering in both directions (4 peerings); no spoke-to-spoke peering
- NSGs on each spoke subnet: allow ICMP from 10.0.0.0/8, allow SSH only from the hub, deny all other VNet traffic (overrides Azure's default AllowVnetInBound)
- Linux test VMs with static private IPs and no public IPs, built with a `for_each` loop

## Test results

**Spoke 1's effective routes:** the hub (10.0.0.0/16) is reachable through VNetPeering. There is no route to spoke 2 (10.2.0.0/16), so that traffic falls into `10.0.0.0/8 → None` and is dropped.

![Route table](docs/route-table-spoke1.png)

**Spoke 1 → hub:** 0% packet loss

![Ping hub](docs/ping-hub-success.png)

**Spoke 1 → spoke 2:** 100% packet loss. VNet peering is non-transitive.

![Ping spoke 2](docs/ping-spoke2-fail.png)

## Troubleshooting along the way

- **Plan showed 17 resources instead of 21:** `nsg.tf` held unaccepted editor suggestions instead of real code. Found it by comparing the plan's resource list against the design.
- **`SkuNotAvailable` for Standard_B1s:** a regional capacity restriction.
- **Quota of 0 for the Bsv2 family:** checked limits with `az vm list-usage` and allowed sizes with `az vm list-skus`, then chose `Standard_D2als_v6`.
- **v6 sizes require NVMe:** added a `disk_controller_type` variable (default SCSI) so the code still works with older sizes.

VM size and disk controller are set in `terraform.tfvars`, so the code itself didn't change.

## How to run

1. `az login`
2. Create `terraform.tfvars`:
   ```
   subscription_id = "your-subscription-id"
   # optional overrides:
   # vm_size              = "Standard_D2als_v6"
   # disk_controller_type = "NVMe"
   ```
3. `terraform init`, then `terraform plan`, then `terraform apply`
4. When finished: `terraform destroy`

## What I learned

- VNet peering is non-transitive: spokes need a router or firewall in the hub plus user-defined routes to reach each other.
- The difference between a capacity restriction and a subscription quota, and how to check both from the CLI.
- Keeping state and secrets out of Git with `.gitignore`, and changing settings through variables instead of editing code.

## Next steps

- Route spoke-to-spoke traffic through the hub with UDRs
- Store Terraform state remotely in an Azure Storage account
- Run `terraform plan` automatically with GitHub Actions