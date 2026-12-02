# OpenStack Windows VM Bootstrap

OpenTofu configuration that deploys a set of Windows Server VMs (default 3) on
OpenStack. Each VM boots from a Cinder volume, attaches to an existing project
network, and gets a dedicated security group allowing RDP.

## What gets created

| Resource | Count | Name |
| --- | --- | --- |
| Compute instance (boot from volume) | `vm_count` | `<org_code>-<environment>-win-<NN>` |
| Boot volume (from image) | `vm_count` | managed by Nova via `block_device` |
| Security group | 1 | `<org_code>-<environment>-win-sg` |
| Security group rules (RDP 3389/tcp, ICMP) | 2 per CIDR | |

Existing resources referenced by ID: the Windows image, the flavor and the
project network.

## Prerequisites

- OpenTofu 1.6 or newer
- A `clouds.yaml` entry for the target project
  (`~/.config/openstack/clouds.yaml`, `/etc/openstack/clouds.yaml` or
  `./clouds.yaml`). `clouds.yaml` is git-ignored; never commit it.
- Project quota for `vm_count` instances, volumes and the total volume size
- A Windows image in Glance that runs cloudbase-init and prompts for the
  Administrator password on first login

## Quick start

```sh
cp terraform.tfvars.example terraform.tfvars   # edit values
tofu init
tofu plan -out=tfplan
tofu apply -parallelism=1 tfplan   # see Parallelism below
tofu output vms
```

## Parallelism

Apply with `-parallelism=1`:

```sh
tofu plan -out=tfplan
tofu apply -parallelism=1 tfplan
```

Windows boot-from-volume builds take several minutes each. With the default
parallelism, intermittent `408 Request Time-out` responses from the compute
API's load balancer have been observed while OpenTofu polls for an instance to
become `ACTIVE`. The VM itself builds successfully, but OpenTofu marks it
tainted and would replace it on the next apply. Building one VM at a time has
not shown the error. Expect roughly 4 to 8 minutes per VM.

If a VM is left tainted after a 408:

1. Confirm the instance is `ACTIVE` in Horizon.
2. Keep it: `tofu untaint 'openstack_compute_instance_v2.windows["<vm-name>"]'`
3. Run `tofu plan` and confirm there are no changes.

If the instance is in `ERROR`, skip the untaint and re-run the apply to replace
it.

## Inputs

| Variable | Required | Default | Description |
| --- | --- | --- | --- |
| `cloud` | yes | | Cloud name in `clouds.yaml` |
| `org_code` | yes | | 2 to 4 lowercase chars, starts with a letter |
| `environment` | yes | | `dev`, `tst`, `stg` or `prd` |
| `image_id` | yes | | Glance image ID |
| `flavor_id` | yes | | Flavor ID for all VMs |
| `network_id` | yes | | Existing project network ID |
| `rdp_allowed_cidrs` | no | `[]` | CIDRs allowed RDP and ICMP; empty = no ingress |
| `vm_count` | no | `3` | Number of VMs (1 to 99) |
| `boot_volume_size` | no | `80` | Boot volume size in GB |
| `boot_volume_type` | no | `null` | Cinder volume type, `null` = cloud default |
| `delete_volume_on_termination` | no | `true` | Delete boot volume with the VM |
| `metadata` | no | `{}` | Extra instance metadata (owner, project, cost_centre, ...) |

## Outputs

| Output | Description |
| --- | --- |
| `vms` | Map of VM name to `id` and `private_ip` |
| `security_group_id` | ID of the VM security group |

## Naming and metadata

- Hostnames follow `<org_code>-<environment>-win-<NN>`. Input validation keeps
  the longest possible name at 15 characters, the Windows NetBIOS limit.
- Every instance carries baseline metadata: `managed_by`, `stack`,
  `environment`, `org_code`, `os_family` (see `locals.tf`). Values in
  `metadata` are added on top; baseline keys cannot be overridden.

## First login

The image sets no password at build time. For each VM:

1. Open the console in Horizon, or get a URL with
   `openstack --os-cloud <cloud> console url show <vm-name>`.
2. Set the Administrator password when prompted.
3. RDP to the `private_ip` from `tofu output vms`, from a host inside
   `rdp_allowed_cidrs`. There are no floating IPs.

## Day-2 operations

- **Add or remove VMs:** change `vm_count`. Lowering it destroys the
  highest-numbered VMs only.
- **Change flavor:** update `flavor_id`; OpenStack resizes the instances
  (reboot required).
- **Change image:** forces replacement of every VM. Plan carefully.
- **Tear down:** `tofu destroy`. Boot volumes are deleted too unless
  `delete_volume_on_termination = false`.

## State

State is stored locally in `terraform.tfstate` and is git-ignored. It is the
only record of what this configuration manages: back it up, or move to a
remote backend before more than one person operates this stack.

## Roadmap

- WinRM over HTTPS for configuration management (stage 2)
- Active Directory domain join
