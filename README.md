# Network Engineering & Infrastructure Automation

A collection of network engineering labs focused on routing architecture, infrastructure as code, configuration management, network automation, and operational validation.

These projects apply production-oriented engineering practices to reproducible virtual network environments, including Git-based change control, modular configurations, credential management, deployment planning, and configuration drift detection.

## Featured Projects

### SR-MPLS / MPLS L3VPN

A Cisco CML service-provider network implementing Segment Routing over MPLS and BGP MPLS Layer 3 VPN services.

**Technologies and capabilities:**

- Cisco Catalyst 8000V
- IS-IS Level 2
- SR-MPLS and Prefix-SIDs
- MPLS forwarding and label verification
- MP-BGP VPNv4
- Customer VRFs, route distinguishers and route targets
- Terraform-based infrastructure provisioning
- Ansible and Nornir operational verification
- Python-based console automation

**Topology:** PE1 — P1 — PE2

[Explore SR-MPLS Lab](sr-mpls-lab/)

### Multi-Protocol Routing Testbench

An independent five-router Cisco CML environment designed to test routing interoperability, redistribution, convergence, forwarding behavior and failure recovery.

**Technologies and capabilities:**

- Cisco IOSv
- OSPF, EIGRP and eBGP
- Bidirectional route redistribution
- Prefix lists, route maps and route tagging
- Redundant routing paths
- RIB, FIB and CEF verification
- Management VRF and SSH connectivity
- Terraform-managed nodes, links and lifecycle
- Ansible running-configuration auditing
- Linux-based packet capture and network diagnostics

**Primary topology:** SRC — R1 — R2 — R3 — R4 — RCV

**Redundant path:** R1 — R5 — R2

[Explore Routing Testbench](routing-testbench/)

### Containerlab

Container-based networking experiments using Nokia SR Linux and Linux endpoints.

[Explore Containerlab](containerlab/)

## Network Automation

| Technology | Application |
|---|---|
| Terraform | Declarative infrastructure provisioning and lifecycle management |
| Ansible | Operational verification and configuration drift detection |
| Nornir | Inventory-driven network automation |
| Python | SSH connectivity, console interaction and configuration verification |
| Git | Version control, feature branches and pull requests |
| Cisco CML | Virtual network infrastructure and protocol validation |
| Containerlab | Container-based network environments |
| Linux | Packet capture, traffic generation and network diagnostics |

## Engineering Workflow

1. Define topology, addressing and configuration requirements.
2. Maintain infrastructure definitions and configuration templates in Git.
3. Develop changes in feature branches.
4. Validate Terraform configuration and review deployment plans.
5. Deploy infrastructure through controlled changes.
6. Verify control-plane and data-plane operation.
7. Audit running configurations against the intended Git baseline.
8. Review and merge changes through pull requests.

## Security and Credential Management

- Credentials are supplied through local environment variables or interactive authentication where applicable.
- Terraform state and sensitive variable files are excluded from version control.
- Generated private keys and live configuration backups are excluded.
- Configuration templates are maintained separately from raw device backups.
- Git history and committed files are scanned using Gitleaks.

## Scope

These are personal engineering labs, not production infrastructure or former employer configurations. Individual projects contain implementation notes, prerequisites, verification procedures and known limitations.

The repository is actively maintained as a platform for exploring network architecture, automation and operational engineering.