# Multi-Protocol Routing Testbench

## Overview

An independent five-router Cisco CML environment designed to validate routing protocol interoperability, route redistribution, convergence, forwarding behavior and network failure recovery.

The infrastructure is managed through Terraform, with configuration templates maintained in Git and operational validation performed using Ansible and Linux diagnostic tools.

## Network Topology

```mermaid
flowchart LR
    SRC[SRC] --- R1
    R1 ---|OSPF| R2
    R1 ---|OSPF| R5
    R5 ---|OSPF| R2
    R2 ---|EIGRP| R3
    R3 ---|eBGP| R4
    R4 --- RCV[RCV]
```

## Routing Architecture

| Component | Implementation |
|---|---|
| Platform | Cisco IOSv |
| OSPF | Process 10, Area 0 |
| EIGRP | AS 100 |
| eBGP | AS 65003 and AS 65004 |
| Redistribution | OSPF ↔ EIGRP ↔ BGP |
| Routing policy | Prefix lists, route maps and route tagging |
| Redundancy | R1–R5–R2 alternate path |
| Management | Dedicated management VRF and SSH |

## Endpoint Addressing

| Endpoint | Address | Gateway |
|---|---|---|
| SRC | 172.16.10.10/24 | 172.16.10.1 |
| RCV | 172.16.20.10/24 | 172.16.20.1 |

See [Interface Map](docs/INTERFACE-MAP.md) for additional topology information.

## Infrastructure as Code

Terraform manages the CML infrastructure through modular resource definitions.

```text
terraform/
├── lab.tf
├── lifecycle.tf
├── links.tf
├── management.tf
├── nodes.tf
├── outputs.tf
├── provider.tf
├── terraform.tfvars.example
├── variables.tf
└── versions.tf
```

Router startup configurations are maintained separately in the `configs/` directory.

The Terraform provider is pinned to CiscoDevNet/cml2 version 0.8.5 for compatibility with the original CML environment.

## Deployment Workflow

Prerequisites:

- Cisco Modeling Labs instance with compatible node definitions and images.
- Network connectivity to the CML controller.
- Terraform installed.
- Appropriate CML credentials and resource capacity.

```bash
cd routing-testbench/terraform

terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review all proposed infrastructure changes before applying.

```bash
terraform apply
terraform output
terraform state list
```

Unexpected resource replacements or destructive changes must be investigated before deployment.

## Configuration Management and Drift Detection

Ansible provides operational configuration auditing against the intended Git configuration baseline.

The audit workflow includes:

- SSH connectivity through the management VRF.
- Running configuration collection.
- Local configuration backups.
- Comparison against intended configuration files.
- Configuration drift reporting without modifying device configurations.

See [Ansible Automation](automation/ansible/README.md).

## Operational Validation

| Test | Status |
|---|---|
| IPv4 forwarding, ARP and CEF | Validated |
| OSPF adjacency and convergence | Validated |
| Redundant path failover | Validated |
| EIGRP and BGP redistribution | Validated |
| BGP RIB failure behavior | Validated |
| BGP inbound routing policy | Validated |
| End-to-end TCP connectivity | Validated |
| MTU and fragmentation behavior | Validated |
| DNS resolution and packet analysis | Validated |
| Ansible configuration drift audit | Validated |
| DHCP relay | Planned |
| IPv6 and Neighbor Discovery | Planned |

### Diagnostic Commands

```text
show ip route
show ip cef
show ip ospf neighbor
show ip ospf database
show ip eigrp neighbors
show ip bgp summary
show ip bgp
```

Linux endpoint diagnostics include:

```bash
ip addr
ip route
ip neigh
ping
tracepath
tcpdump
dig
ss
```

## Security and Change Control

- Credentials are supplied externally or interactively.
- Terraform state and sensitive variable files are excluded from Git.
- Live configuration backups and local Ansible inventories are excluded.
- Infrastructure changes are reviewed using Terraform plans.
- Git feature branches and pull requests provide change history.
- Intentional failure scenarios are restored to the intended configuration baseline.

## Current Development

The original Terraform deployment uses Alpine Linux Desktop endpoints. Ubuntu 24.04 has been tested successfully as the source endpoint to provide a more comprehensive Linux diagnostic toolset.

Migration of both endpoints to Ubuntu through Terraform, including persistent network initialization, remains in development.

Additional protocol testing and automation enhancements are planned.

## Scope

This is a personal engineering lab intended to demonstrate network architecture, infrastructure automation, operational troubleshooting and controlled infrastructure changes.