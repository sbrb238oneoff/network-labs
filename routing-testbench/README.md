# Routing Testbench — Cisco CML / Terraform

Independent five-router lab: SRC–R1–R2–R3–R4–RCV with redundant R1–R5–R2 path.

**Purpose:** OSPF, EIGRP, BGP, route redistribution, VRF-Lite, ACL, IPsec and multicast practice.

**Existing `sr-mpls-lab` remains untouched.** This directory has independent CML resources and Terraform state.

## Device inventory

- Five **IOSv** routers: R1, R2, R3, R4, R5.
- Two CML **Desktop** nodes (Alpine Linux with XFCE/VNC): SRC and RCV.
- Seven fixed-slot links. No external connector in v1; hosts are isolated from the public Internet.
- Startup configs configure **only interfaces and loopbacks**, not OSPF/EIGRP/BGP yet.
- See [docs/INTERFACE-MAP.md](docs/INTERFACE-MAP.md) and [docs/ROADMAP.md](docs/ROADMAP.md).

## Prerequisites

- Active Cisco DevNet CML reservation and VPN from Mac.
- CML HTTPS controller reachable (prior reservation was `https://10.10.20.161`).
- Node definitions and images for `iosv` and `desktop` present in the CML controller.
- Sufficient CML CPU/RAM/node quota for **7 nodes**.
- Terraform installed on **Mac Terminal**. Python venv **not required**.
- Existing Git clone at `/Users/scottb71/network-labs`.

Provider is intentionally pinned at `CiscoDevNet/cml2 = 0.8.5` for compatibility with previous CML setup. Modern provider >=0.9 requires CML >=2.9. Pin should be revisited after confirming controller version.

## Provision

On **Mac Terminal** (VPN already connected, Python venv NO):

```bash
cd /Users/scottb71/network-labs/routing-testbench/terraform
terraform init
terraform fmt -check
terraform validate
```

Use the default address from `variables.tf`, or override for a new reservation:

```bash
export TF_VAR_cml_address="https://10.10.20.161"
```

Password is deliberately NOT in the repo: `terraform plan` prompts for `cml_password`.

```bash
terraform plan
```

Expected fresh plan **without existing state**: lab (1), router nodes (5), desktop nodes (2), links (7), lifecycle (1) = **16 create**. If any **replacements or destroys** appear unexpectedly, STOP.

When the plan is safe, deploy:

```bash
terraform apply
terraform output
terraform state list
```

Do not run apply if the Cisco reservation is expired or the intended nodes are unavailable.

## Verify

CML Workbench: open **Routing Testbench**. IOSv routers should have configured interfaces up/up after boot.

R1 console:

```text
show ip interface brief
ping 10.0.12.2
ping 10.0.15.2
```

R2 console:

```text
show ip interface brief
ping 10.0.23.2
ping 10.0.25.1
```

SRC Desktop VNC (CML Workbench, then Linux terminal):

```sh
ip route
ping -c 3 172.16.10.1
```

RCV Desktop VNC:

```sh
ip route
ping -c 3 172.16.20.1
```

**Do not expect SRC↔RCV end-to-end ping yet.** That is the next routing exercise.

## Git workflow (single existing monorepo)

On **Mac or OrbStack `netlab` terminal**, Python venv NO:

```bash
cd /Users/scottb71/network-labs
git status --short --branch
git switch main
git pull --ff-only
git switch -c feature/routing-testbench-terraform
# Copy this routing-testbench folder into repo before staging
git add routing-testbench
git diff --cached --check
git commit -m "Add five-router CML routing testbench Terraform scaffold"
git push -u origin feature/routing-testbench-terraform
```

Merge PR into `main` when reviewed, then pull `main` as in the existing workflow. Never `git init` inside `routing-testbench`.

## Safety / limitations

- Keep Terraform state, variable secrets, and passwords out of Git. `.terraform.lock.hcl` should be committed after `terraform init`.
- Current provider may plan **node/link replacement when startup config changes**. Review each plan before apply. For live protocol practice use device CLI and save canonical configs deliberately; do not apply a destructive refresh accidentally.
- If a DevNet reservation has expired, state may refer to a vanished CML controller. Do not remove state unless that is confirmed.
- Desktop VNC is available through CML UI; direct VNC exposure to a Mac is not assumed.
- No live controller connection is available to the author of this scaffold. Validation against CML must run on the user's Mac.
