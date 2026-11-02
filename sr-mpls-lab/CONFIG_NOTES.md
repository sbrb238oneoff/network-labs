# SR-MPLS / MPLS L3VPN lab — clean configuration snapshots

Source: `SR-MPLS_Lab_L3VPN.yaml` extracted from the working Cisco CML lab.

Nodes and links:
- PE1 Gi1 (10.0.12.1/30) <-> P1 Gi1 (10.0.12.2/30)
- P1 Gi2 (10.0.23.1/30) <-> PE2 Gi1 (10.0.23.2/30)
- PE loopbacks 10.255.0.1/32 and 10.255.0.3/32, P loopback 10.255.0.2/32
- IS-IS L2, SR-MPLS Prefix-SID indices 101/102/103, iBGP VPNv4 AS 65000
- CUSTOMER_A: PE1 192.168.10.1/32 (RD 65000:1); PE2 192.168.20.1/32 (RD 65000:2); RT 65000:100

This package contains clean **configuration templates**, not byte-identical device backups.
Generated self-signed certificates, platform-specific license UDI serials, hardware/runtime defaults,
and live control-plane state were omitted. The full CML YAML export is the authoritative
restorable backup.

`license boot level network-advantage addon dna-advantage` is required for MPLS/SR CLI
on this CAT8000V 17.15.01a virtual image. A fresh node may need a save + reload before
those commands become active. This has NOT been tested as a clean Terraform rebuild.

Keep the complete CML YAML locally. Do not commit it or `.tfstate` to Git without checking
for private keys, passwords or other sensitive content.

Suggested verification after recreating:
- `show isis neighbors`
- `show isis segment-routing`
- `show mpls forwarding-table`
- `show bgp vpnv4 unicast all summary` (PE1/PE2)
- `show ip route vrf CUSTOMER_A` (PE1/PE2)
- `ping vrf CUSTOMER_A 192.168.20.1 source 192.168.10.1` (PE1)

For Terraform integration, add to each cml2_node resource, e.g.:
  `configuration = file("${path.module}/../configs/pe1.cfg")`
Do not apply this change against the current running lab before reviewing `terraform plan`
and the provider's behavior with existing nodes. Test on a new, isolated CML lab first.
