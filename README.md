# oci-free-vps

Provisions an Arm VPS on Oracle Cloud Infrastructure (OCI) with [OpenTofu](https://opentofu.org), sized to fit the [Always Free](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm) allowance.

## What it creates

| Resource | Details |
| --- | --- |
| Compute instance | `VM.Standard.A1.Flex`, 2 OCPUs, 12 GB RAM, 200 GB boot volume, public IP |
| Network | VCN (`10.0.0.0/16`), public subnet (`10.0.1.0/24`), internet gateway and route table |
| SSH key | 4096-bit RSA key pair; the private key is written to `src/id_ed25519` (the file is RSA despite its name) |
| Budget | Monthly budget of 1.00 on the whole tenancy, with an email alert when actual spending reaches 100% |

The instance uses the entire Always Free A1 and block storage allowance (2 OCPUs, 12 GB RAM and 200 GB, as of December 2026). If your tenancy already has other A1 instances or volumes, you may be charged. The budget only sends an alert; it does not stop spending.

## Prerequisites

- An OCI account. Always Free compute must be created in your **home region**.
- [OpenTofu](https://opentofu.org/docs/intro/install/) 1.0 or later
- The [OCI CLI](https://docs.oracle.com/en-us/iaas/Content/API/SDKDocs/cliinstall.htm), used below to set up credentials and find an image
- Bash and an SSH client

The dev container installs all of these tools. It bind-mounts `~/.ssh/github` from the host, so that file must exist, or remove the mount from `.devcontainer/devcontainer.json`.

## Setup

1. **Configure OCI credentials.** The provider reads the `DEFAULT` profile in `~/.oci/config`.

   ```bash
   oci setup config
   ```

   Choose your home region, then add the generated public key to your user's API keys in the OCI console. In the dev container, `~/.oci` is not persisted across rebuilds, so keep a backup.

2. **Create the `.env` file.**

   ```bash
   ./Taskfile setup
   ```

3. **Fill in `.env`.**

   | Variable | Value |
   | --- | --- |
   | `TF_VAR_tenancy_ocid` | OCID of your tenancy (root compartment) |
   | `TF_VAR_compartment_id` | OCID of the compartment to create the resources in; can be the tenancy OCID |
   | `TF_VAR_image_id` | OCID of an Arm-compatible Ubuntu image in your region |
   | `TF_VAR_alert_email` | Email address that receives the budget alerts; separate several with commas |

   Use plain `KEY=value` lines, without quotes, comments or blank lines, and end the file with a newline.

   To list compatible images:

   ```bash
   oci compute image list \
     --compartment-id <tenancy-ocid> \
     --operating-system "Canonical Ubuntu" \
     --shape VM.Standard.A1.Flex \
     --sort-by TIMECREATED \
     --query 'data[].{name:"display-name", id:id}' \
     --output table
   ```

## Usage

```bash
./Taskfile tf.plan    # preview the changes
./Taskfile tf.apply   # create or update the resources
./Taskfile ssh        # connect to the VPS as ubuntu
```

`tf.apply` and `tf.destroy` run **without asking for confirmation**.

| Task | Description |
| --- | --- |
| `setup` | Create `.env` from `.env.example` |
| `tf.plan` | Show pending changes and save the plan to `src/tfplan` (`tf.apply` makes its own plan and does not use this file) |
| `tf.apply` | Apply pending changes |
| `tf.apply.retry [seconds]` | Retry the apply until OCI has capacity (default: every 120 seconds) |
| `tf.destroy` | Destroy everything, including the VPS and its data |
| `ssh [command]` | Open a shell on the VPS, or run a remote command |
| `format` | Format shell, JSON and OpenTofu files (needs `shfmt`, `file` and Node.js) |
| `help` | List the available tasks |

In the dev container, `run` is an alias for `./Taskfile`.

## Troubleshooting

### Out of host capacity

Free Arm capacity is often exhausted. Keep retrying until some is available:

```bash
./Taskfile tf.apply.retry 300
```

The loop stops on any other error. If your region has several availability domains, you can also change the `availability_domains[0]` index in `src/compute_instance.tf`.

### A service on the VPS is unreachable

The subnet uses the VCN's default security list, which allows inbound SSH but not ports such as 80 and 443. Add ingress rules for the ports you need. Ubuntu images on OCI also ship with restrictive `iptables` rules, so open the ports on the instance too.

### The instance was stopped or reclaimed

Oracle may reclaim Always Free instances that stay idle for 7 days, meaning CPU (95th percentile), network and memory use are all below 20%.

## Sensitive files

Do not commit or share these files:

- `.env` and its copies in `.history/`
- `src/id_ed25519`
- `src/terraform.tfstate` and `src/terraform.tfstate.backup`, which contain the private key in plain text
- `src/tfplan`

They are all covered by `.gitignore`. A [gitleaks](https://github.com/gitleaks/gitleaks) pre-commit hook also scans commits for secrets. The dev container sets it up; elsewhere, install [pre-commit](https://pre-commit.com) and run `pre-commit install`.

State is stored locally only. Back it up securely: without it, OpenTofu can no longer manage or destroy these resources.
