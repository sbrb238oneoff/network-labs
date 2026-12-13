# SR-MPLS / MPLS Layer 3 VPN Lab

## Overview

A virtual service-provider backbone built using Cisco Catalyst 8000V routers within Cisco Modeling Labs (CML). The project focuses on Segment Routing, MPLS forwarding, VPN service delivery, infrastructure provisioning and automated operational verification.

## Network Architecture

```mermaid
flowchart LR
    CE1[Customer A] --- PE1[PE1]
    PE1 ---|SR-MPLS| P1[P1]
    P1 ---|SR-MPLS| PE2[PE2]
    PE2 --- CE2[Customer A]
```

### Control Plane

| Component | Implementation |
|---|---|
| Underlay | IS-IS Level 2 |
| Transport | SR-MPLS |
| Prefix-SID indices | 101, 102, 103 |
| Overlay | MP-BGP VPNv4 |
| BGP AS | 65000 |
| Customer VRF | CUSTOMER_A |
| Route target | 65000:100 |
| Route distinguishers | 65000:1, 65000:2 |

### IP Addressing

| Device | Loopback |
|---|---|
| PE1 | 10.255.0.1/32 |
| P1 | 10.255.0.2/32 |
| PE2 | 10.255.0.3/32 |

## Infrastructure as Code

Terraform manages the CML infrastructure, including router nodes, endpoint resources, topology links and management connectivity.

Configuration templates are maintained independently from Terraform state and live device configuration backups.

Infrastructure changes follow a Git-based workflow with feature branches, deployment plan review and pull requests.

## Network Automation

| Tool | Purpose |
|---|---|
| Terraform | Infrastructure provisioning |
| Ansible | Router verification and operational state collection |
| Nornir | Inventory-driven operational checks |
| Python | Console automation and configuration export verification |
| Git | Version control and change management |

## Operational Verification

The following checks are used to validate control-plane and data-plane operation:

```text
show isis neighbors
show isis segment-routing
show mpls forwarding-table
show bgp vpnv4 unicast all summary
show ip route vrf CUSTOMER_A
ping vrf CUSTOMER_A 192.168.20.1 source 192.168.10.1
```

Verification focuses on:

- IS-IS adjacency establishment
- Segment Routing Prefix-SID distribution
- MPLS label installation and forwarding
- VPNv4 BGP session establishment
- VRF route import and export
- Customer VRF reachability

## Repository Structure

```text
sr-mpls-lab/
├── automation/
│   ├── ansible/
│   └── cml_console.py
├── configs/
│   ├── pe1.cfg
│   ├── p1.cfg
│   └── pe2.cfg
├── nornir/
├── python/
├── terraform/
├── CONFIG_NOTES.md
└── README.md
```

## Security

- Credentials are supplied externally where required.
- Terraform state and sensitive runtime artifacts are excluded from Git.
- Configuration templates are sanitized before publication.
- Generated certificates and private keys are not committed.

## Platform Requirements and Limitations

- Cisco Modeling Labs with Catalyst 8000V images.
- Cisco IOS XE 17.15.01a was used for the original configuration snapshots.
- MPLS and Segment Routing require the appropriate licensing configuration.
- Fresh deployments may require a save and reload to activate certain features.
- A complete clean Terraform rebuild of the documented configuration snapshots has not yet been validated.

Additional implementation details are available in [CONFIG_NOTES.md](CONFIG_NOTES.md).

## Engineering Objectives

This project demonstrates service-provider routing architecture, declarative infrastructure management, configuration standardization and automated network verification in a controlled lab environment.